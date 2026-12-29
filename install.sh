#!/bin/bash
# Installs kde-steam-taskbar-progress for the current user and starts it at login.
# Run again to update. Remove with: ./install.sh --uninstall
set -euo pipefail

name=kde-steam-taskbar-progress
src=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
bin="$HOME/.local/bin/$name"
unit="$HOME/.config/systemd/user/$name.service"

if [ "$(id -u)" -eq 0 ]; then
    echo "Run this as your normal user, not with sudo." >&2
    exit 1
fi

case "${1:-}" in
    "") ;;
    --uninstall)
        systemctl --user disable --now "$name.service" 2>/dev/null || true
        rm -f "$bin" "$unit"
        systemctl --user daemon-reload
        echo "Uninstalled."
        exit 0 ;;
    *)
        echo "Usage: $0 [--uninstall]" >&2
        exit 2 ;;
esac

if ! /usr/bin/python3 -c 'from gi.repository import Gio' 2>/dev/null; then
    echo "Installing python-gobject (needs your password)..."
    sudo pacman -S --needed python-gobject
fi

install -Dm755 "$src/$name" "$bin"
install -Dm644 "$src/$name.service" "$unit"
systemctl --user daemon-reload
systemctl --user enable "$name.service"
systemctl --user restart "$name.service"

sleep 2
if systemctl --user is-active --quiet "$name.service"; then
    echo "Installed and running. It will start automatically at login."
else
    echo "Installed, but the service isn't running. Recent log:" >&2
    journalctl --user -u "$name.service" -n 20 --no-pager >&2
    exit 1
fi
