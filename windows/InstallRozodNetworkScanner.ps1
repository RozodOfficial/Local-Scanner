$ErrorActionPreference = "Stop"

$WindowsDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$AppDir = Split-Path -Parent $WindowsDir
$PythonCommand = Get-Command py -ErrorAction SilentlyContinue
$PythonExecutable = $null
$PythonArgs = @()

if ($PythonCommand) {
    $PythonExecutable = $PythonCommand.Source
    $PythonArgs = @("-3")
} else {
    $PythonCommand = Get-Command python -ErrorAction SilentlyContinue
    if ($PythonCommand) {
        $PythonExecutable = $PythonCommand.Source
    } else {
        $Winget = Get-Command winget -ErrorAction SilentlyContinue
        if (-not $Winget) {
            throw "Python 3 was not found and winget is unavailable. Install Python 3 from https://www.python.org/downloads/windows/ with the Tcl/Tk feature, then rerun this installer."
        }

        & $Winget.Source install --id Python.Python.3.12 --exact --scope user `
            --accept-package-agreements --accept-source-agreements
        if ($LASTEXITCODE -ne 0) {
            throw "Python installation failed. Install Python 3 with Tcl/Tk support, then rerun this installer."
        }

        $LauncherPath = Join-Path $env:LOCALAPPDATA "Programs\Python\Launcher\py.exe"
        $PythonPath = Join-Path $env:LOCALAPPDATA "Programs\Python\Python312\python.exe"
        if (Test-Path $LauncherPath) {
            $PythonExecutable = $LauncherPath
            $PythonArgs = @("-3")
        } elseif (Test-Path $PythonPath) {
            $PythonExecutable = $PythonPath
        } else {
            throw "Python was installed. Close and reopen PowerShell, then rerun this installer."
        }
    }
}

$TkinterAvailable = $false
try {
    & $PythonExecutable @PythonArgs -c "import tkinter"
    $TkinterAvailable = ($LASTEXITCODE -eq 0)
} catch {
    $TkinterAvailable = $false
}

if (-not $TkinterAvailable) {
    $Winget = Get-Command winget -ErrorAction SilentlyContinue
    if (-not $Winget) {
        throw "Python was found, but Tkinter is unavailable. Install Python 3 with Tcl/Tk support from https://www.python.org/downloads/windows/, then rerun this installer."
    }

    & $Winget.Source install --id Python.Python.3.12 --exact --scope user `
        --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) {
        throw "Python with Tkinter could not be installed."
    }

    $LauncherPath = Join-Path $env:LOCALAPPDATA "Programs\Python\Launcher\py.exe"
    $PythonPath = Join-Path $env:LOCALAPPDATA "Programs\Python\Python312\python.exe"
    if (Test-Path $LauncherPath) {
        $PythonExecutable = $LauncherPath
        $PythonArgs = @("-3.12")
    } elseif (Test-Path $PythonPath) {
        $PythonExecutable = $PythonPath
        $PythonArgs = @()
    } else {
        throw "Python with Tkinter was installed. Close and reopen PowerShell, then rerun this installer."
    }

    & $PythonExecutable @PythonArgs -c "import tkinter"
    if ($LASTEXITCODE -ne 0) {
        throw "Python 3.12 was installed, but Tkinter is unavailable."
    }
}

$RequirementsPath = Join-Path $WindowsDir "requirements.txt"
& $PythonExecutable @PythonArgs -m pip install -r $RequirementsPath
if ($LASTEXITCODE -ne 0) {
    throw "Python dependency installation failed."
}

$PythonPath = & $PythonExecutable @PythonArgs -c "import sys; print(sys.executable)"
if ($LASTEXITCODE -ne 0) {
    throw "Could not determine the installed Python executable."
}
$PythonwPath = Join-Path (Split-Path -Parent $PythonPath.Trim()) "pythonw.exe"
if (-not (Test-Path $PythonwPath)) {
    throw "pythonw.exe was not found beside Python. Reinstall Python 3 with Tcl/Tk support, then rerun this installer."
}

$LogoPath = Join-Path $AppDir "local-scanner.jpeg"
$IconPath = Join-Path $AppDir "local-scanner.ico"
if (Test-Path $LogoPath) {
    $IconScript = 'import sys; from PIL import Image; Image.open(sys.argv[1]).save(sys.argv[2], format="ICO", sizes=[(256, 256), (64, 64), (48, 48), (32, 32), (16, 16)])'
    & $PythonExecutable @PythonArgs -c $IconScript $LogoPath $IconPath
    if ($LASTEXITCODE -ne 0) {
        throw "Could not create the Start menu icon from local-scanner.jpeg."
    }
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
$ScriptPath = Join-Path $AppDir "local_scanner.py"

$WScriptShell = New-Object -ComObject WScript.Shell
$Shortcut = $WScriptShell.CreateShortcut($ShortcutPath)
$Shortcut.TargetPath = $PythonwPath
$Shortcut.Arguments = "`"$ScriptPath`""
$Shortcut.WorkingDirectory = $AppDir
$Shortcut.Description = "Discover devices on a local network"
if (Test-Path $IconPath) {
    $Shortcut.IconLocation = "$IconPath,0"
}
$Shortcut.Save()

Write-Host "Windows setup complete."
Write-Host "Start menu shortcut: $ShortcutPath"
