param(
    [switch]$Dev
)

$ErrorActionPreference = "Stop"
$env:BLOOD_CACHE_DIR = "C:\Users\Public\.blood-cache"

New-Item -ItemType Directory -Force -Path target | Out-Null
if ($Dev) {
    blood build bs_studio.main -o target/vamplay.exe
} else {
    blood build bs_studio.main --release -o target/vamplay.exe
}
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

if (Test-Path "assets\icon.ico") {
    & "$PSScriptRoot\set-exe-icon.ps1" -ExePath "target\vamplay.exe" -IcoPath "assets\icon.ico"
}
