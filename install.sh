#!/usr/bin/env bash
set -euo pipefail

SELF_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"
UNIT_DIR="$HOME/.config/systemd/user"
APP_DIR="$HOME/.local/share/applications"

missing=()
command -v python3 >/dev/null 2>&1 || missing+=("python3")
command -v bluetoothctl >/dev/null 2>&1 || missing+=("bluez")
if ((${#missing[@]})); then
    printf 'Missing required packages: %s\n' "${missing[*]}" >&2
    printf 'On Fedora: sudo dnf install python3 bluez\n' >&2
    exit 1
fi

if ! command -v rofi >/dev/null 2>&1; then
    printf 'Warning: rofi not found. Install it for the menu: sudo dnf install rofi\n' >&2
fi
if ! command -v notify-send >/dev/null 2>&1; then
    printf 'Warning: notify-send not found. Install libnotify for notifications.\n' >&2
fi

mkdir -p "$BIN_DIR" "$UNIT_DIR" "$APP_DIR"
install -m 0755 "$SELF_DIR/q30-mode" "$BIN_DIR/q30-mode"
install -m 0644 "$SELF_DIR/q30-normal.service" "$UNIT_DIR/q30-normal.service"
cat > "$APP_DIR/q30-mode.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Soundcore Q30 Mode
Comment=Set the Soundcore Q30 ambient sound mode
Exec="$BIN_DIR/q30-mode" menu
Icon=audio-headphones
Terminal=false
Categories=AudioVideo;Audio;
EOF
chmod 0644 "$APP_DIR/q30-mode.desktop"

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$APP_DIR" >/dev/null 2>&1 || true
fi

if command -v systemctl >/dev/null 2>&1 && systemctl --user show-environment >/dev/null 2>&1; then
    systemctl --user daemon-reload
    systemctl --user enable q30-normal.service
    systemctl --user restart q30-normal.service
    printf '\nAuto-Normal service enabled and started.\n'
else
    printf '\nCould not reach the systemd user manager.\n'
    printf 'Enable the service later with:\n'
    printf '  systemctl --user daemon-reload\n'
    printf '  systemctl --user enable --now q30-normal.service\n'
fi

printf '\nInstalled q30-mode.\n'
printf '  Menu:    %s menu\n' "$BIN_DIR/q30-mode"
printf '  Status:  %s status\n' "$BIN_DIR/q30-mode"
printf '  Service: systemctl --user status q30-normal.service\n\n'
printf 'Pair the Q30 with this machine before using it.\n'
printf 'If a command reports no ACK, close or force-stop the Soundcore app on your phone.\n'
