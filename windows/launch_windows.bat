@echo off
setlocal

cd /d "%~dp0.."

py -3 "%~dp0..\local_scanner.py"
if not errorlevel 1 goto :eof

python "%~dp0..\local_scanner.py"
if not errorlevel 1 goto :eof

echo Python was not found. Install Python 3 and enable the "py" launcher.
pause
