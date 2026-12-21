@echo off
setlocal

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0UpdateRozodNetworkScanner.ps1"
if errorlevel 1 (
    echo.
    echo Update failed. See the message above for details.
    pause
    exit /b 1
)

echo.
echo Update complete. Rozod Network Scanner is ready to launch.
pause
