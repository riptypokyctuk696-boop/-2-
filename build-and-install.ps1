# ChaosMod Windows build and install (v0.3.0 - native Fool override)
# Requires .NET 9 SDK; does NOT invoke MegaDot/Godot.
# Usage: .\build-and-install.ps1 -GameDir "D:\SteamLibrary\steamapps\common\Slay the Spire 2"
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$GameDir
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$projectRoot = $PSScriptRoot
$GameDir = (Resolve-Path -LiteralPath $GameDir -ErrorAction Stop).Path
$csproj = Join-Path $projectRoot 'ChaosMod.csproj'
$gameDll = Join-Path $GameDir 'data_sts2_windows_x86_64\sts2.dll'
if (-not (Test-Path -LiteralPath $gameDll -PathType Leaf)) {
    throw "Slay the Spire 2 assembly not found: $gameDll"
}

# The testing computer has an SDK in the user-local dotnet directory, while
# C:\Program Files\dotnet contains only a runtime. Prefer the SDK directory.
$userDotnet = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'Microsoft\dotnet\dotnet.exe'
$dotnet = $null
if (Test-Path -LiteralPath $userDotnet -PathType Leaf) {
    $dotnet = $userDotnet
} else {
    $command = Get-Command 'dotnet.exe' -ErrorAction SilentlyContinue
    if ($null -ne $command) { $dotnet = $command.Source }
}
if ([string]::IsNullOrWhiteSpace($dotnet)) {
    throw 'dotnet.exe not found. Install .NET 9 SDK before building.'
}

$dotnetDir = Split-Path -Path $dotnet -Parent
$previousPath = $env:PATH
$previousRoot = $env:DOTNET_ROOT
try {
    $env:PATH = "$dotnetDir;$previousPath"
    $env:DOTNET_ROOT = $dotnetDir
    $sdks = @(& $dotnet --list-sdks)
    if ($LASTEXITCODE -ne 0 -or -not ($sdks | Where-Object { $_ -match '^9\.' })) {
        throw "dotnet 9 SDK unavailable. Executable: $dotnet ; installed SDKs: $($sdks -join ', ')"
    }
    Write-Host "Using .NET: $dotnet"
    Write-Host "Installed SDKs: $($sdks -join '; ')"

    $cache = Join-Path $projectRoot '.chaos-build-cache'
    $staging = Join-Path $cache 'staging'
    New-Item -ItemType Directory -Path $staging -Force | Out-Null
    Set-Content -LiteralPath (Join-Path $cache '.gdignore') -Value '' -Encoding ascii

    $pck = Join-Path $staging 'ChaosMod.pck'
    # Remove any previous package: a skipped or failed pack must never be treated
    # as a successful build because an older PCK happens to exist.
    if (Test-Path -LiteralPath $pck) { Remove-Item -LiteralPath $pck -Force }

    Write-Host '1/3 Build C# and pack resources (.NET + standalone PckPacker)...'
    Write-Host 'MegaDot is not used.'
    & $dotnet build $csproj -c Release "-p:Sts2Path=$GameDir" "-p:PckPackerOutputPath=$pck" '-p:PckPackerEnabled=true'
    if ($LASTEXITCODE -ne 0) { throw 'dotnet build failed. Send the complete terminal output to ChatGPT.' }

    Write-Host '2/3 Verify DLL, PCK and manifest...'
    # Standard Godot.NET.Sdk output location (confirmed in the v0.1.1 build log).
    $dllPath = Join-Path $projectRoot '.godot\mono\temp\bin\Release\ChaosMod.dll'
    if (-not (Test-Path -LiteralPath $dllPath -PathType Leaf)) {
        # SDK versions may use a different Release path; fall back to an explicit
        # Release-only file search, not any old Debug DLL.
        $dllCandidates = @(Get-ChildItem -LiteralPath $projectRoot -Recurse -File -Filter 'ChaosMod.dll' |
            Where-Object { $_.FullName -match '[\\/]Release[\\/]' } |
            Sort-Object LastWriteTimeUtc -Descending)
        if ($dllCandidates.Count -eq 0) { throw 'C# build reported success but Release ChaosMod.dll was not found.' }
        $dllPath = $dllCandidates[0].FullName
    }
    $manifest = Join-Path $projectRoot 'ChaosMod.json'
    foreach ($file in @($dllPath, $pck, $manifest)) {
        if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
            throw "Required build output missing: $file . PckPacker may have skipped; inspect build messages."
        }
        if ((Get-Item -LiteralPath $file).Length -le 128) {
            throw "Required build output unexpectedly small: $file"
        }
    }

    # PCK format v3 begins with GDPC; this also rejects HTML/error pages or a
    # stale Godot log accidentally copied as a .pck file.
    $pckBytes = [System.IO.File]::ReadAllBytes($pck)
    $magic = [System.Text.Encoding]::ASCII.GetString($pckBytes, 0, 4)
    if ($magic -ne 'GDPC') { throw "PCK magic invalid: $magic" }
    $pckText = [System.Text.Encoding]::UTF8.GetString($pckBytes)
    foreach ($assetPath in @(
        'ChaosMod/localization/zhs/cards.json',
        'ChaosMod/localization/zhs/relics.json',
        'ChaosMod/localization/eng/cards.json',
        'ChaosMod/localization/eng/relics.json',
        'ChaosMod/images/card_portraits/mixed_attack.png.import',
        'ChaosMod/images/card_portraits/mixed_defense.png.import',
        'ChaosMod/images/relic_core.png.import'
    )) {
        if (-not $pckText.Contains($assetPath)) {
            throw "PCK lacks expected resource path: $assetPath"
        }
    }
    $cardJson = Get-Content -LiteralPath (Join-Path $projectRoot 'ChaosMod\localization\zhs\cards.json') -Raw -Encoding UTF8
    if (-not $cardJson.Contains('CHAOSMOD-MIXED_ATTACK')) { throw 'Chinese localization appears incorrect (Mixed Attack missing).' }
    Write-Host "Validated: DLL=$((Get-Item -LiteralPath $dllPath).Length) bytes; PCK=$($pckBytes.Length) bytes; GDPC and resources OK."

    Write-Host '3/3 Install after verifying all outputs...'
    $modDir = Join-Path $GameDir 'mods\ChaosMod'
    if (Test-Path -LiteralPath $modDir -PathType Container) {
        # Preserve the previous sixth-character version outside mods/ so its
        # custom card registrations never collide with the new DLL.
        $existing = @('ChaosMod.dll', 'ChaosMod.json', 'ChaosMod.pck') |
            Where-Object { Test-Path -LiteralPath (Join-Path $modDir $_) -PathType Leaf }
        if ($existing.Count -gt 0) {
            $backupRoot = Join-Path $GameDir 'ChaosMod-backups'
            $stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
            $backupDir = Join-Path $backupRoot "ChaosMod-before-FoolOverride-$stamp"
            New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
            foreach ($item in $existing) {
                Copy-Item -LiteralPath (Join-Path $modDir $item) -Destination (Join-Path $backupDir $item) -Force
            }
            Write-Host "Backed up old ChaosMod files to $backupDir"
        }
    }
    New-Item -ItemType Directory -Path $modDir -Force | Out-Null
    Copy-Item -LiteralPath $dllPath -Destination (Join-Path $modDir 'ChaosMod.dll') -Force
    Copy-Item -LiteralPath $manifest -Destination (Join-Path $modDir 'ChaosMod.json') -Force
    Copy-Item -LiteralPath $pck -Destination (Join-Path $modDir 'ChaosMod.pck') -Force
    Write-Host "SUCCESS: installed to $modDir"
    Write-Host 'Restart STS2, choose vanilla Fool. This release does NOT create an extra character.'
    Write-Host 'SpireAdvisor must load the FOOL model; actual AI play remains to be tested.'
}
finally {
    $env:PATH = $previousPath
    $env:DOTNET_ROOT = $previousRoot
}
