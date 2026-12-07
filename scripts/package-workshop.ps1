# Stage an existing, built ChaosMod for the official Mega Crit Steam Workshop uploader.
# Safe default: stage ONLY. -Upload creates/updates an actual Steam item (initially private).
# No source DLLs, game binaries, saves, or AI models are uploaded.
[CmdletBinding()]
param(
    [string]$GameDir = '',
    [string]$UploaderExe = '',
    [switch]$Upload,
    [switch]$AllowGameVersionMismatch
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$workspace = Join-Path $projectRoot 'workshop\ChaosMod'

function Find-Sts2Game {
    $candidates = New-Object System.Collections.Generic.List[string]
    $steamRoots = New-Object System.Collections.Generic.List[string]
    foreach ($reg in @('HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam')) {
        $value = Get-ItemProperty -Path $reg -ErrorAction SilentlyContinue
        if ($null -ne $value) {
            $a = $value.PSObject.Properties['SteamPath']
            $b = $value.PSObject.Properties['InstallPath']
            if ($null -ne $a -and $a.Value) { $steamRoots.Add([string]$a.Value) }
            elseif ($null -ne $b -and $b.Value) { $steamRoots.Add([string]$b.Value) }
        }
    }
    if (${env:ProgramFiles(x86)}) { $steamRoots.Add((Join-Path ${env:ProgramFiles(x86)} 'Steam')) }
    if ($env:ProgramFiles) { $steamRoots.Add((Join-Path $env:ProgramFiles 'Steam')) }
    foreach ($root in @($steamRoots | Select-Object -Unique)) {
        $candidates.Add((Join-Path $root 'steamapps\common\Slay the Spire 2'))
        $vdf = Join-Path $root 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf -PathType Leaf) {
            $raw = Get-Content -LiteralPath $vdf -Raw -ErrorAction SilentlyContinue
            foreach ($match in [regex]::Matches($raw, '"path"\s+"([^"]+)"')) {
                $library = $match.Groups[1].Value.Replace('\\', '\')
                $candidates.Add((Join-Path $library 'steamapps\common\Slay the Spire 2'))
            }
        }
    }
    foreach ($path in @($candidates | Select-Object -Unique)) {
        if (Test-Path -LiteralPath (Join-Path $path 'SlayTheSpire2.exe') -PathType Leaf) {
            return (Resolve-Path -LiteralPath $path).Path
        }
    }
    throw "Game not found. Re-run with -GameDir 'D:\SteamLibrary\steamapps\common\Slay the Spire 2'"
}

if (-not $GameDir) { $GameDir = Find-Sts2Game }
$GameDir = (Resolve-Path -LiteralPath $GameDir -ErrorAction Stop).Path
if (-not (Test-Path -LiteralPath (Join-Path $GameDir 'SlayTheSpire2.exe') -PathType Leaf)) {
    throw "Not an STS2 directory: $GameDir"
}

$manifestPath = Join-Path $projectRoot 'ChaosMod.json'
$manifest = Get-Content -LiteralPath $manifestPath -Encoding UTF8 -Raw | ConvertFrom-Json
$installed = Join-Path $GameDir 'mods\ChaosMod'
$installedManifest = Join-Path $installed 'ChaosMod.json'
if (-not (Test-Path -LiteralPath $installedManifest -PathType Leaf)) {
    throw "Compiled mod not found: $installed. First run build-and-install.ps1 with the same -GameDir."
}
$runtimeManifest = Get-Content -LiteralPath $installedManifest -Encoding UTF8 -Raw | ConvertFrom-Json
if ($manifest.id -ne 'ChaosMod' -or $runtimeManifest.id -ne 'ChaosMod') { throw 'Unexpected mod ID; expected ChaosMod.' }
if ($runtimeManifest.version -ne $manifest.version) {
    throw "Installed version $($runtimeManifest.version) differs from repository $($manifest.version). Rebuild first."
}
if (-not $runtimeManifest.has_dll -or -not $runtimeManifest.has_pck) { throw 'Manifest must require DLL and PCK.' }
if (-not ($runtimeManifest.dependencies | Where-Object { $_.id -eq 'BaseLib' })) {
    throw 'Missing BaseLib dependency in installed manifest.'
}

$versionFile = Join-Path $GameDir 'release_info.json'
if (Test-Path -LiteralPath $versionFile -PathType Leaf) {
    $gameRelease = Get-Content -LiteralPath $versionFile -Raw -Encoding UTF8 | ConvertFrom-Json
    $installedGameVersion = ([string]$gameRelease.version) -replace '^[vV]', ''
    if ($installedGameVersion -ne '0.114.0') {
        $warning = "Installed game is $installedGameVersion; ChaosMod targets 0.114.0 (public-beta)."
        if (-not $AllowGameVersionMismatch) { throw "$warning Rebuild/test for the new game version first." }
        Write-Warning $warning
    }
} else {
    Write-Warning 'release_info.json unavailable; game version could not be confirmed. Verify v0.114.0 manually.'
}

$inputs = @('ChaosMod.dll', 'ChaosMod.pck', 'ChaosMod.json')
foreach ($name in $inputs) {
    $path = Join-Path $installed $name
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing compiled file: $path" }
    if ((Get-Item -LiteralPath $path).Length -le 128) { throw "Unexpectedly small mod file: $path" }
}
$pckFile = Join-Path $installed 'ChaosMod.pck'
$magicBytes = [System.IO.File]::ReadAllBytes($pckFile)
if ([System.Text.Encoding]::ASCII.GetString($magicBytes, 0, 4) -ne 'GDPC') {
    throw "Invalid ChaosMod.pck magic: $pckFile"
}

New-Item -ItemType Directory -Force -Path $workspace | Out-Null
$configFile = Join-Path $workspace 'workshop.json'
if (-not (Test-Path -LiteralPath $configFile -PathType Leaf)) {
    throw "Missing workshop.json: $configFile (download the whole GitHub project)"
}
$config = Get-Content -LiteralPath $configFile -Encoding UTF8 -Raw | ConvertFrom-Json
if (-not ($config.dependencies -contains 3737335127)) {
    throw 'workshop.json must list BaseLib Steam item 3737335127 as a dependency.'
}

$imageFile = Join-Path $workspace 'image.png'
if (-not (Test-Path -LiteralPath $imageFile -PathType Leaf)) {
    Copy-Item -LiteralPath (Join-Path $projectRoot 'ChaosMod\mod_image.png') -Destination $imageFile
}
$imageSize = (Get-Item -LiteralPath $imageFile).Length
if ($imageSize -le 0 -or $imageSize -ge 1MB) { throw "Workshop image must be <1 MB: $imageFile" }

# Replace ONLY upload content; never delete workshop.json, image.png, or mod_id.txt.
$target = Join-Path $workspace 'content'
if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Recurse -Force }
New-Item -ItemType Directory -Path $target | Out-Null
foreach ($name in $inputs) {
    # The repository manifest has the current author/display metadata; the DLL and PCK come from the tested installation.
    $src = if ($name -eq 'ChaosMod.json') { $manifestPath } else { Join-Path $installed $name }
    Copy-Item -LiteralPath $src -Destination (Join-Path $target $name) -Force
}
Write-Host 'Workshop payload staged:' -ForegroundColor Green
foreach ($name in $inputs) { Write-Host "  content/$name" }
Write-Host "  image.png ($imageSize bytes)"
Write-Host "  Steam workspace: $workspace"
Write-Host "  BaseLib required item: 3737335127"
Write-Host "  Initial visibility: $($config.visibility)"
if (Test-Path -LiteralPath (Join-Path $workspace 'mod_id.txt')) {
    Write-Host 'Existing mod_id.txt preserved; next upload updates that item.'
}
if (-not $Upload) {
    Write-Host 'Staging completed. Nothing was uploaded to Steam.' -ForegroundColor Yellow
    Write-Host 'To publish privately: run again with -Upload, with Steam running and logged in.'
    return
}

$gameProcess = Get-Process -Name 'SlayTheSpire2' -ErrorAction SilentlyContinue
if ($gameProcess) { throw 'Close Slay the Spire 2 before uploading to avoid racing the installed files.' }
if (-not (Get-Process -Name 'steam' -ErrorAction SilentlyContinue)) {
    throw 'Steam desktop client must be running and logged in before publishing.'
}

if ($UploaderExe) {
    $UploaderExe = (Resolve-Path -LiteralPath $UploaderExe -ErrorAction Stop).Path
} else {
    $toolRoot = Join-Path $projectRoot 'tools\ModUploader-v0.2.0'
    $found = @(Get-ChildItem -LiteralPath $toolRoot -Recurse -File -Filter 'ModUploader.exe' -ErrorAction SilentlyContinue)
    if ($found.Count -eq 0) {
        $toolZip = Join-Path $projectRoot 'tools\ModUploader-win-x64-v0.2.0.zip'
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $toolZip) | Out-Null
        $url = 'https://github.com/megacrit/sts2-mod-uploader/releases/download/v0.2.0/ModUploader-win-x64.zip'
        $sha256 = '2b55c19cc5932235ca9dbd663ca07d04e5d5a0018402303199f9b4ec8ca06578'
        Write-Host 'Downloading official Mega Crit ModUploader v0.2.0 ...'
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Invoke-WebRequest -Uri $url -OutFile $toolZip -UseBasicParsing
        $actual = (Get-FileHash -LiteralPath $toolZip -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($actual -ne $sha256) {
            Remove-Item -LiteralPath $toolZip -Force
            throw "ModUploader download SHA-256 mismatch: $actual"
        }
        Expand-Archive -LiteralPath $toolZip -DestinationPath $toolRoot -Force
        $found = @(Get-ChildItem -LiteralPath $toolRoot -Recurse -File -Filter 'ModUploader.exe')
    }
    if ($found.Count -eq 0) { throw 'ModUploader.exe not found after extraction.' }
    $UploaderExe = $found[0].FullName
}

Write-Host 'Uploading to Steam using the official Mega Crit tool...' -ForegroundColor Cyan
Write-Host "  Uploader: $UploaderExe"
$previous = Get-Location
try {
    Set-Location -LiteralPath (Split-Path -Parent $UploaderExe)
    & $UploaderExe upload -w $workspace
    $status = $LASTEXITCODE
} finally { Set-Location -LiteralPath $previous.Path }
if ($status -ne 0) { throw "Upload failed ($status). Check the ModUploader log near the executable." }
$idPath = Join-Path $workspace 'mod_id.txt'
if (Test-Path -LiteralPath $idPath -PathType Leaf) {
    $id = (Get-Content -LiteralPath $idPath -Raw).Trim()
    Write-Host "Workshop item: https://steamcommunity.com/sharedfiles/filedetails/?id=$id" -ForegroundColor Green
} else {
    Write-Warning 'Uploader returned success, but mod_id.txt was not found; check the Steam item.'
}
Write-Host 'IMPORTANT: If this was the first upload, accept the Steam Workshop legal agreement if prompted.'