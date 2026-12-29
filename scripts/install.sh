#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
INSTALL_DIR="${HOME}/.local/bin"
BIN_PATH="${INSTALL_DIR}/bloodvein"
AUTOSTART_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/autostart"
DESKTOP_FILE="${AUTOSTART_DIR}/bloodvein.desktop"
AUTOSTART=1
START_NOW=0

for arg in "$@"; do
  case "$arg" in
    --no-autostart) AUTOSTART=0 ;;
    --start) START_NOW=1 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

bash "$REPO_ROOT/build.sh" "$REPO_ROOT/bloodvein"
mkdir -p "$INSTALL_DIR"
cp "$REPO_ROOT/bloodvein" "$BIN_PATH"
chmod +x "$BIN_PATH"
echo "Installed $BIN_PATH"

if [ "$AUTOSTART" -eq 1 ]; then
  mkdir -p "$AUTOSTART_DIR"
  cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Type=Application
Name=BloodVein
Comment=Audio-reactive blood veins & beat-reactive caption buttons (X11 experimental)
Exec=${BIN_PATH}
Terminal=false
X-GNOME-Autostart-enabled=true
EOF
  echo "Registered XDG autostart entry: $DESKTOP_FILE"
fi

if [ -n "${WAYLAND_DISPLAY:-}" ]; then
  echo "Note: WAYLAND_DISPLAY is set. BloodVein Linux backend targets X11 (or XWayland windows only)."
fi

if [ "$START_NOW" -eq 1 ]; then
  nohup "$BIN_PATH" >/dev/null 2>&1 &
  echo "Started BloodVein in the background (PID $!)."
else
  echo "Run 'bloodvein' (or 'bloodvein --demo') to launch. Ensure ${INSTALL_DIR} is on PATH."
fi
