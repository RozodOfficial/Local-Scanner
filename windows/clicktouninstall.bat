@echo off
setlocal

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0UninstallRozodNetworkScanner.ps1"
if errorlevel 1 (
    echo.
    echo Uninstallation failed. See the message above for details.
    pause
    exit /b 1
)

pause
