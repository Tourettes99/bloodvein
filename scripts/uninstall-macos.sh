#!/usr/bin/env bash
set -euo pipefail

BIN_PATH="${HOME}/.local/bin/bloodvein"
PLIST_PATH="${HOME}/Library/LaunchAgents/com.bloodvein.app.plist"

if [ -f "$PLIST_PATH" ]; then
  launchctl unload "$PLIST_PATH" 2>/dev/null || true
  rm -f "$PLIST_PATH"
fi
pkill -f "$BIN_PATH" 2>/dev/null || true
rm -f "$BIN_PATH"
echo "Uninstalled BloodVein macOS binary and LaunchAgent."
