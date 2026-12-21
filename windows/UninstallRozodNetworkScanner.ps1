$ErrorActionPreference = "Stop"

if (-not $env:LOCALAPPDATA) {
    throw "Windows per-user app data could not be located. Sign in to Windows and retry."
}

$AppDir = Join-Path $env:LOCALAPPDATA "Local-Scanner"
$SettingsPath = Join-Path $AppDir "local_scanner_settings.json"
$ShortcutPath = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\Rozod Network Scanner.lnk"

if (-not (Test-Path $AppDir)) {
    Write-Host "Rozod Network Scanner is not installed."
    exit 0
}

Write-Host "This removes Local Scanner files from: $AppDir"
Write-Host "The settings file and installed Python dependencies will be kept."
$Confirmation = Read-Host "Continue? [y/N]"
if ($Confirmation -notin @("y", "Y", "yes", "YES", "Yes")) {
    Write-Host "Uninstall cancelled."
    exit 0
}

Remove-Item -LiteralPath $ShortcutPath -Force -ErrorAction SilentlyContinue
Get-ChildItem -LiteralPath $AppDir -Force |
    Where-Object { $_.FullName -ne $SettingsPath } |
    Remove-Item -Recurse -Force

Write-Host "Local Scanner files and Start Menu shortcut removed. Settings and dependencies were kept."
