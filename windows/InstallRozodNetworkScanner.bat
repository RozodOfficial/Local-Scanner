@echo off
setlocal

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0InstallRozodNetworkScanner.ps1"
if errorlevel 1 (
    echo.
    echo Installation failed. See the message above for details.
    pause
    exit /b 1
)

echo.
echo Installation complete. Search for Rozod Network Scanner in the Start menu.
pause
