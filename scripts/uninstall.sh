#!/usr/bin/env bash
set -euo pipefail

BIN_PATH="${HOME}/.local/bin/bloodvein"
DESKTOP_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/autostart/bloodvein.desktop"

pkill -f "$BIN_PATH" 2>/dev/null || true
rm -f "$BIN_PATH" "$DESKTOP_FILE"
echo "Uninstalled BloodVein and removed XDG autostart entry."
