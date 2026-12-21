# Rozod Network Scanner

A desktop app for discovering devices on a local network. It uses
Python and Tkinter and supports Raspberry Pi OS, Debian-based Linux, and
Windows.

## Features

- Check a private network range for ping responses, hostnames, MAC addresses,
  and selected TCP ports.
- Scan private IPv4 and IPv6 CIDR ranges. Scans are limited to 256 addresses;
  typical IPv6 `/64` networks must be narrowed to a smaller range.
- Show possible vendor, device, and operating-system clues. These guesses
  may be incomplete or inaccurate.
- Export scan results to CSV and compare two CSV exports.
- Save default TCP ports and choose a color theme.
- View the project's license from the Settings screen.

## Supported platforms

- Windows 10/11
- Raspberry Pi OS and Debian-based Linux systems with a graphical desktop

Compatibility can depend on OS packages and desktop environment. Windows uses
built-in `ping`, `arp`, and `nbtstat` commands; no apt repositories or Linux
network tools are required.

## Windows installation

Download and extract the repository ZIP:

[Download the repository as a ZIP](https://github.com/RozodOfficial/Local-Scanner/archive/refs/heads/main.zip)

From the extracted folder, double-click `windows/install.bat`. It installs
Python 3.12 with `winget` if Python is missing, checks for Tkinter, installs
Pillow, copies the scanner to `%LOCALAPPDATA%\Local-Scanner`, and creates a
Start menu shortcut that launches the installed copy. You can move or remove
the extracted ZIP folder after installation. If upgrading an older setup,
this installer also migrates settings and `oui.txt` from the previous
Start menu shortcut's folder when those files are still there.

If `winget` is unavailable, install Python 3 from
[python.org](https://www.python.org/downloads/windows/) with Tcl/Tk support,
then run `windows/install.bat` again.

To update later, download and extract the latest ZIP, then double-click
`windows/update.bat`. It updates the installed copy, refreshes Python
dependencies, and keeps your settings and `oui.txt` vendor database.

To keep vendor lookup available without downloading data, copy an IEEE
`oui.txt` file into the extracted repository folder before installing. Updates
preserve an existing `oui.txt` in the per-user installation.

To uninstall, download and extract the repository ZIP if needed, then
double-click `windows/uninstall.bat` and confirm. It removes the installed app
files and Start menu shortcut, but keeps `local_scanner_settings.json` and
Python dependencies.

## Install with Pi-Apps

If Rozod Network Scanner is available in Pi-Apps, install it there. The
Pi-Apps installer downloads the program and installs its required packages.
Then launch it from your applications menu.

## Manual installation (Debian and Raspberry Pi OS)

These instructions are for Raspberry Pi OS and Debian-based Linux systems
with a graphical desktop. Compatibility with every Debian-based distribution
or version is not guaranteed.

Open a terminal and run:

```bash
sudo apt update && sudo apt install -y \
    git \
    python3 \
    python3-tk \
    python3-pil \
    python3-pil.imagetk \
    avahi-daemon \
    ieee-data \
    avahi-utils \
    libnss-mdns \
    samba-common-bin

APP_PARENT="${XDG_DATA_HOME:-$HOME/.local/share}"
APP_DIR="$APP_PARENT/Local-Scanner"
DESKTOP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
DESKTOP_FILE="$DESKTOP_DIR/local-scanner.desktop"

mkdir -p "$APP_PARENT" "$DESKTOP_DIR" || exit 1

if [ -d "$APP_DIR/.git" ]; then
    git -C "$APP_DIR" pull --ff-only || exit 1
else
    git clone https://github.com/RozodOfficial/Local-Scanner.git "$APP_DIR" || exit 1
fi

if [ ! -f "$APP_DIR/local_scanner.py" ] || [ ! -f "$APP_DIR/install" ]; then
    echo "Error: required Local Scanner files were not found in $APP_DIR" >&2
    exit 1
fi

bash "$APP_DIR/install" || exit 1

cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Name=Rozod Network Scanner
Comment=Scan for devices on a local network
Exec=python3 "$APP_DIR/local_scanner.py"
Path=$APP_DIR
Icon=$APP_DIR/local-scanner.jpeg
Terminal=false
Type=Application
Categories=Network;Utility;
EOF

chmod 644 "$DESKTOP_FILE"
echo "Installed. Launch Rozod Network Scanner from your applications menu."
```

To update later, run `bash update` from the cloned `Local-Scanner` folder. It
fast-forwards the current branch and reruns the setup script, while keeping
`local_scanner_settings.json` and `oui.txt`.

To uninstall, run `bash uninstall` from the cloned `Local-Scanner` folder and
confirm. It removes the app files and applications-menu shortcut, but keeps
`local_scanner_settings.json` and installed system/Python dependencies.
