#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
INSTALL_DIR="${HOME}/.local/bin"
BIN_PATH="${INSTALL_DIR}/bloodvein"
PLIST_DIR="${HOME}/Library/LaunchAgents"
PLIST_PATH="${PLIST_DIR}/com.bloodvein.app.plist"
WITH_LAUNCHAGENT=0

for arg in "$@"; do
  case "$arg" in
    --with-launchagent) WITH_LAUNCHAGENT=1 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

bash "$REPO_ROOT/build.sh" "$REPO_ROOT/bloodvein"
mkdir -p "$INSTALL_DIR"
cp "$REPO_ROOT/bloodvein" "$BIN_PATH"
chmod +x "$BIN_PATH"
echo "Installed $BIN_PATH"

if [ "$WITH_LAUNCHAGENT" -eq 1 ]; then
  mkdir -p "$PLIST_DIR"
  cat > "$PLIST_PATH" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>com.bloodvein.app</string>
  <key>ProgramArguments</key><array><string>${BIN_PATH}</string></array>
  <key>RunAtLoad</key><true/>
</dict>
</plist>
EOF
  echo "Wrote LaunchAgent: $PLIST_PATH (load with: launchctl load $PLIST_PATH)"
fi

echo "macOS backend is EXPERIMENTAL (CoreGraphics/Accessibility permission probe + DSP runner)."
echo "Test your build now with:"
echo "  ${BIN_PATH} --list-windows"
echo "  ${BIN_PATH} --demo --frames 120"
