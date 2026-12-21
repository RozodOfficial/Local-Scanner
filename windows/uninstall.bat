@echo off
setlocal

set "UNINSTALL_SCRIPT=%TEMP%\RozodNetworkScannerUninstall-%RANDOM%.ps1"
copy /y "%~dp0UninstallRozodNetworkScanner.ps1" "%UNINSTALL_SCRIPT%" >nul
if errorlevel 1 (
    echo Could not prepare the uninstaller.
    pause
    exit /b 1
)

pushd "%TEMP%"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%UNINSTALL_SCRIPT%"
set "RESULT=%ERRORLEVEL%"
del "%UNINSTALL_SCRIPT%" >nul 2>nul
popd
if not "%RESULT%"=="0" (
    echo.
    echo Uninstallation failed. See the message above for details.
    pause
    exit /b 1
)

pause
