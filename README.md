# Rozod Network Scanner

A desktop app for discovering devices on a local network. It uses
Python and Tkinter and is designed for Raspberry Pi OS and Debian-based
Linux systems with a graphical desktop.

## Features

- Check a private network range for ping responses, hostnames, MAC addresses,
  and selected TCP ports.
- Show possible vendor, device, and operating-system clues. These guesses
  may be incomplete or inaccurate.
- Export scan results to CSV and compare two CSV exports.
- Save default TCP ports and choose a color theme.
- View the project's license from the Settings screen.

## Supported platforms

The app is intended for Raspberry Pi OS and Debian-based Linux systems with
a graphical desktop. Compatibility can depend on the operating system
version, available packages, and desktop environment. Other Linux
distributions and operating systems may need different packages or changes;
they are not currently guaranteed to work.

## Install with Pi-Apps

If Rozod Network Scanner is available in Pi-Apps, install it there. The
Pi-Apps installer downloads the program and installs its required packages.
Then launch it from your applications menu.

## Manual installation

These instructions are for Raspberry Pi OS and Debian-based Linux systems
with a graphical desktop. Compatibility with every Debian-based distribution
or version is not guaranteed.

Open a terminal and run:

```bash
#!/bin/bash
set -e

sudo apt update
sudo apt install -y \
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

APP_PARENT="$HOME/.local/share"
APP_DIR="$APP_PARENT/Local-Scanner"
DESKTOP_DIR="$APP_PARENT/applications"
DESKTOP_FILE="$DESKTOP_DIR/local-scanner.desktop"

mkdir -p "$APP_PARENT" "$DESKTOP_DIR"

if [ -d "$APP_DIR/.git" ]; then
    git -C "$APP_DIR" pull --ff-only
else
    git clone https://github.com/RozodOfficial/Local-Scanner.git "$APP_DIR"
fi

if [ ! -f "$APP_DIR/local_scanner.py" ]; then
    echo "Error: local_scanner.py was not found in $APP_DIR" >&2
    exit 1
fi

if [ ! -f "$APP_DIR/install" ]; then
    echo "Error: install script was not found in $APP_DIR" >&2
    exit 1
fi

bash "$APP_DIR/install"

cat > "$DESKTOP_FILE" <
