$ErrorActionPreference = "Stop"

if (-not $env:LOCALAPPDATA) {
    throw "Windows per-user app data could not be located. Sign in to Windows and retry."
}

$AppDir = Join-Path $env:LOCALAPPDATA "Local-Scanner"
$WindowsDir = Join-Path $AppDir "windows"
if (-not (Test-Path (Join-Path $AppDir "local_scanner.py"))) {
    throw "Rozod Network Scanner is not installed. Run install.bat first."
}

$TempDir = Join-Path $env:TEMP ("RozodNetworkScannerUpdate-" + [guid]::NewGuid().ToString("N"))
$ZipPath = Join-Path $TempDir "update.zip"
$ExtractDir = Join-Path $TempDir "extracted"
$ArchiveUrl = "https://github.com/RozodOfficial/Local-Scanner/archive/refs/heads/main.zip"

try {
    New-Item -ItemType Directory -Force -Path $ExtractDir | Out-Null
    Invoke-WebRequest -Uri $ArchiveUrl -OutFile $ZipPath -UseBasicParsing
    Expand-Archive -LiteralPath $ZipPath -DestinationPath $ExtractDir -Force

    $ArchiveRoot = Get-ChildItem -LiteralPath $ExtractDir -Directory |
        Select-Object -First 1
    if (-not $ArchiveRoot -or
        -not (Test-Path (Join-Path $ArchiveRoot.FullName "local_scanner.py")) -or
        -not (Test-Path (Join-Path $ArchiveRoot.FullName "windows\requirements.txt"))) {
        throw "The downloaded update did not contain the expected Local Scanner files."
    }

    & robocopy $ArchiveRoot.FullName $AppDir /E /XF local_scanner_settings.json oui.txt /XD .git /NFL /NDL /NJH /NJS /NP
    if ($LASTEXITCODE -ge 8) {
        throw "Could not copy the updated application files."
    }

    $LegacyFiles = @(
        "installhere.bat",
        "install_windows.bat",
        "install_windows.ps1",
        "clicktoupdate.bat",
        "clicktouninstall.bat",
        "uninstall_windows.ps1"
    )
    foreach ($Name in $LegacyFiles) {
        $LegacyPath = Join-Path $WindowsDir $Name
        if (Test-Path $LegacyPath) {
            Remove-Item -LiteralPath $LegacyPath -Force
        }
    }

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
            throw "Python 3 was not found. Run install.bat to repair the installation."
        }
    }

    $RequirementsPath = Join-Path $WindowsDir "requirements.txt"
    & $PythonExecutable @PythonArgs -m pip install --upgrade -r $RequirementsPath
    if ($LASTEXITCODE -ne 0) {
        throw "Python dependency update failed."
    }

    $LogoPath = Join-Path $AppDir "local-scanner.jpeg"
    $IconPath = Join-Path $AppDir "local-scanner.ico"
    if (Test-Path $LogoPath) {
        $IconScript = 'import sys; from PIL import Image; Image.open(sys.argv[1]).save(sys.argv[2], format="ICO", sizes=[(256, 256), (64, 64), (48, 48), (32, 32), (16, 16)])'
        & $PythonExecutable @PythonArgs -c $IconScript $LogoPath $IconPath
        if ($LASTEXITCODE -ne 0) {
            throw "Could not refresh the Start menu icon from local-scanner.jpeg."
        }
    }

    $PythonPath = & $PythonExecutable @PythonArgs -c "import sys; print(sys.executable)"
    if ($LASTEXITCODE -ne 0) {
        throw "Could not determine the installed Python executable."
    }
    $PythonwPath = Join-Path (Split-Path -Parent $PythonPath.Trim()) "pythonw.exe"
    if (-not (Test-Path $PythonwPath)) {
        throw "pythonw.exe was not found beside Python. Repair the Python installation, then rerun the updater."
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

    Write-Host "Rozod Network Scanner updated from main."
    Write-Host "Installed files: $AppDir"
    Write-Host "Your settings and oui.txt vendor database were kept."
} finally {
    if (Test-Path $TempDir) {
        Remove-Item -LiteralPath $TempDir -Recurse -Force
    }
}
