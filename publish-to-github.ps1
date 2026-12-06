# Sync the working source files to an EXISTING GitHub repository; never creates a new repository.
# Requires Git for Windows and GitHub credentials (e.g. gh auth login, Git Credential Manager).
[CmdletBinding()]
param(
    [string]$RepoUrl = 'https://github.com/riptypokyctuk696-boop/-2-.git'
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
function Check-Exit([string]$What) { if ($LASTEXITCODE -ne 0) { throw "$What failed ($LASTEXITCODE)" } }
foreach ($name in @('git.exe')) {
    if (-not (Get-Command $name -ErrorAction SilentlyContinue)) { throw "$name not installed" }
}
$root = $PSScriptRoot
if (-not (Test-Path -LiteralPath (Join-Path $root 'ChaosMod.csproj'))) { throw 'Open the ChaosMod source root.' }
$temporary = Join-Path ([System.IO.Path]::GetTempPath()) ('ChaosMod-git-sync-' + [guid]::NewGuid().ToString('N'))
try {
    & git clone --branch main $RepoUrl $temporary
    Check-Exit 'Clone existing repo'
    # Mirror only source files. Do not publish game binaries, build caches or credentials.
    $excluded = @('.git', '.godot', '.nuget', 'obj', 'bin', '.chaos-build-cache', '.vs', '.vscode', '.idea', '__pycache__')
    Get-ChildItem -LiteralPath $root -Force | ForEach-Object {
        if ($excluded -contains $_.Name -or $_.Name -like '*.log' -or $_.Name -like '*.zip') { return }
        Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $temporary $_.Name) -Recurse -Force
    }
    Push-Location $temporary
    try {
        & git add --all
        Check-Exit 'Stage files'
        & git diff --cached --quiet
        if ($LASTEXITCODE -ne 0) {
            & git commit -m 'Update ChaosMod sources'
            Check-Exit 'Create commit'
            & git push origin main
            Check-Exit 'Push'
        } else {
            Write-Host 'Already up to date.'
        }
        Write-Host "Repository synchronized: $RepoUrl"
    }
    finally { Pop-Location }
}
finally {
    if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Recurse -Force }
}
