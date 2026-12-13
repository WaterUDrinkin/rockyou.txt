#!/usr/bin/env bash
# One-time setup: installs tmux, copies the launcher, adds a double-click icon.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/oscp-launcher"

if ! command -v tmux >/dev/null 2>&1; then
  sudo apt update && sudo apt install -y tmux
fi

mkdir -p "$DEST"
cp "$HERE/kali-oscp-start.sh" "$DEST/"
chmod +x "$DEST/kali-oscp-start.sh"

DESKTOP_DIR="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
mkdir -p "$DESKTOP_DIR" "$HOME/.local/share/applications"
ENTRY="$DESKTOP_DIR/OSCP-Workspace.desktop"
cat > "$ENTRY" <<DESK
[Desktop Entry]
Type=Application
Name=OSCP Workspace
Comment=Open updates, Wireshark, Burp and Downloads
Exec=$DEST/kali-oscp-start.sh
Terminal=true
Icon=utilities-terminal
DESK
chmod +x "$ENTRY"
# Mark as trusted so XFCE lets you double-click it.
gio set "$ENTRY" metadata::trusted true 2>/dev/null || true
cp "$ENTRY" "$HOME/.local/share/applications/"

echo "Done. Double-click 'OSCP Workspace' on your Desktop."
echo "If XFCE asks, choose 'Allow Launching' (right-click the icon)."
echo "Edit settings in: $DEST/kali-oscp-start.sh"
