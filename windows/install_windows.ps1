$ErrorActionPreference = "Stop"

$WindowsDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$AppDir = Split-Path -Parent $WindowsDir
$Python = $null

if (Get-Command py -ErrorAction SilentlyContinue) {
    $Python = "py"
} elseif (Get-Command python -ErrorAction SilentlyContinue) {
    $Python = "python"
} else {
    throw "Python 3 was not found. Install Python 3 with Tkinter support, then rerun this installer."
}

$PythonArgs = @("-3", "-m")
if ($Python -eq "python") {
    $PythonArgs = @("-m")
}

& $Python @PythonArgs pip install --upgrade pip
if ($LASTEXITCODE -ne 0) {
    throw "pip upgrade failed."
}

$RequirementsPath = Join-Path $WindowsDir "requirements.txt"
& $Python @PythonArgs pip install -r $RequirementsPath
if ($LASTEXITCODE -ne 0) {
    throw "Python dependency installation failed."
}

$OuiPath = Join-Path $AppDir "oui.txt"
if (-not (Test-Path $OuiPath)) {
    try {
        Invoke-WebRequest `
            -Uri "https://standards-oui.ieee.org/oui/oui.txt" `
            -OutFile $OuiPath `
            -UseBasicParsing
    } catch {
        Write-Warning "Could not download the OUI vendor database. Vendor lookup will be unavailable until oui.txt is added."
    }
}

$StartMenuDir = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs"
New-Item -ItemType Directory -Force -Path $StartMenuDir | Out-Null
$ShortcutPath = Join-Path $StartMenuDir "Rozod Network Scanner.lnk"

$WScriptShell = New-Object -ComObject WScript.Shell
$Shortcut = $WScriptShell.CreateShortcut($ShortcutPath)
$Shortcut.TargetPath = Join-Path $WindowsDir "launch_windows.bat"
$Shortcut.WorkingDirectory = $AppDir
$Shortcut.Description = "Discover devices on a local network"
$Shortcut.Save()

Write-Host "Windows setup complete."
Write-Host "Start menu shortcut: $ShortcutPath"
