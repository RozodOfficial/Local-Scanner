$ErrorActionPreference = "Stop"

$WindowsDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$AppDir = Split-Path -Parent $WindowsDir
$SettingsPath = Join-Path $AppDir "local_scanner_settings.json"
$ShortcutPath = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\Rozod Network Scanner.lnk"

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
