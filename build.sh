#!/usr/bin/env bash
set -euo pipefail

OUT="${1:-./bloodvein}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OS_NAME="$(uname -s)"

if ! command -v blood >/dev/null 2>&1; then
  echo "error: 'blood' compiler not found on PATH." >&2
  echo "Install Blood from https://github.com/anomalyco/blood/releases:" >&2
  echo "  curl -fsSL https://raw.githubusercontent.com/anomalyco/blood/HEAD/tools/install/install.sh | sh" >&2
  exit 1
fi

case "$OS_NAME" in
  Linux)
    missing=()
    if command -v pkg-config >/dev/null 2>&1; then
      for pkg in x11 xext xfixes libpulse-simple; do
        if ! pkg-config --exists "$pkg"; then
          missing+=("$pkg")
        fi
      done
    else
      for hdr in /usr/include/X11/Xlib.h /usr/include/X11/extensions/Xfixes.h /usr/include/pulse/simple.h; do
        if [ ! -f "$hdr" ]; then
          missing+=("$hdr")
        fi
      done
    fi
    if [ "${#missing[@]}" -gt 0 ]; then
      echo "error: missing required X11/PulseAudio development packages: ${missing[*]}" >&2
      if command -v apt-get >/dev/null 2>&1; then
        echo "  sudo apt-get update && sudo apt-get install -y clang pkg-config libx11-dev libxext-dev libxfixes-dev libpulse-dev" >&2
      elif command -v dnf >/dev/null 2>&1; then
        echo "  sudo dnf install -y clang pkgconf-pkg-config libX11-devel libXext-devel libXfixes-devel pulseaudio-libs-devel" >&2
      elif command -v pacman >/dev/null 2>&1; then
        echo "  sudo pacman -S --needed clang pkgconf libx11 libxext libxfixes libpulse" >&2
      elif command -v zypper >/dev/null 2>&1; then
        echo "  sudo zypper install -y clang pkg-config libX11-devel libXext-devel libXfixes-devel libpulse-devel" >&2
      fi
      exit 1
    fi
    ;;
  Darwin)
    if ! xcode-select -p >/dev/null 2>&1; then
      echo "error: Xcode Command Line Tools are required on macOS." >&2
      echo "  xcode-select --install" >&2
      exit 1
    fi
    ;;
  *)
    echo "warning: unrecognized OS '$OS_NAME'; attempting build anyway." >&2
    ;;
esac

cd "$SCRIPT_DIR"
echo "Building BloodVein ($OS_NAME) -> $OUT ..."
blood build bloodvein.main --opt 3 -o "$OUT"
echo "Built $OUT successfully!"
