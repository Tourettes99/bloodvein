# BloodVein

**100% pure [Blood](https://github.com/anomalyco/blood) title-bar mod** that renders animated, bass-reactive blood veins along window title bars and pulses caption buttons (`—`, `□`, `×`) to separate frequency bands of your music — zero C, C++, Rust, Python, or helper DLLs.

![BloodVein live capture in Antigravity while music is playing](media/bloodvein-demo.gif)

*Real live capture on Windows 11 (3840×1600, 192 DPI) while music is playing. Top-rim veins surge on **Bass (30–145 Hz)** while the center title corridor stays 100% clear (`alpha = 0`) and hollow perimeter rims keep `—`, `□`, and `×` razor sharp as they blink on **Snare/Low-Mid**, **Vocals/Mid**, and **Hi-Hat/Treble**.*

---

## Platform Support

| OS | Status | Audio Capture | Overlay / Window Tracking |
|---|---|---|---|
| **Windows 10 / 11 (x64)** | **Verified live** | WASAPI Loopback via `oleaut32!DispCallFunc` (PCM16/24/32 & Float32) | 3-tier adaptive layered click-through overlay (`IUIAutomation` → `BitBlt` glyph vision → DWM fallback) + optional Windows 11 `DWMWA_BORDER_COLOR` pulse |
| **Linux (X11)** | **Experimental** *(not yet runtime-verified on hardware)* | PulseAudio / PipeWire default monitor via `pa_simple_read` (falls back to idle heartbeat / `--demo`) | 32-bit ARGB `override_redirect` click-through overlay via `XFixes` (`_NET_ACTIVE_WINDOW` / `_NET_FRAME_EXTENTS`). Native Wayland blocks cross-app overlays. |
| **macOS (Apple Silicon)** | **Experimental** *(not yet runtime-verified on hardware)* | `--demo` synthetic 128 BPM DSP runner *(ScreenCaptureKit loopback planned)* | CoreGraphics & Accessibility (`AXIsProcessTrusted`, `CGPreflightScreenCaptureAccess`) permission probe *(floating AppKit `NSWindow` overlay planned)* |

---

## How It Reacts

All DSP runs in pure Blood (`dsp.blood`) using a **1024-point Cooley-Tukey Radix-2 FFT** with a Hann window, automatic integer decimation for high sample rates (`192 kHz → 48 kHz`, `96 kHz → 48 kHz`), energy-preserving multichannel downmixing (5.1/7.1/spatial headphones), adaptive per-band AGC (NaN-safe for long sessions), spectral-flux onset detection, and a resting cardiac lub-dub pulse when silent:

| Visual Element | Frequency Band | Reaction |
|---|---|---|
| **Title-bar blood veins** | **Bass** `30–145 Hz` | Murray's-law branching vascular network swells, glows crimson, and sends traveling pressure waves along the top rim |
| **Minimize (`—`)** | **Low-Mid / Snare** `145–680 Hz` | Hollow perimeter rim blinks sharply on snare hits and low-mid punch |
| **Maximize / Restore (`□`)** | **Mid / Vocals** `680–2650 Hz` | Hollow perimeter rim pulses with vocals, leads, and chords |
| **Close (`×`)** | **Treble / Hi-Hat** `2650–12500 Hz` | Hollow perimeter rim flashes rapidly on hi-hats, claps, and cymbals |
| **Center title & tabs** | — | Strictly kept `alpha = 0` so window titles, browser tabs, URLs, and toolbar buttons remain 100% readable |

---

## Quick Install (Effortless)

### Prerequisites
- Install the **[Blood compiler](https://github.com/anomalyco/blood/releases)** (`v0.0.25` or compatible):
  - **Windows (PowerShell):**
    ```powershell
    Invoke-WebRequest https://raw.githubusercontent.com/anomalyco/blood/HEAD/tools/install/install.ps1 -OutFile install-blood.ps1
    powershell -ExecutionPolicy Bypass -File .\install-blood.ps1
    ```
    Also install **MSVC C++ Build Tools** ("Desktop development with C++") + **Windows 10/11 SDK** and **Clang 16+**.
  - **Linux / macOS:**
    ```sh
    curl -fsSL https://raw.githubusercontent.com/anomalyco/blood/HEAD/tools/install/install.sh | sh
    export PATH="$HOME/.blood/bin:$PATH"
    ```

### Windows (build + auto-start at logon)
```powershell
git clone https://github.com/Tourettes99/bloodvein.git
cd bloodvein
powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1
```
To also overlay **Administrator / elevated** windows (Windows UIPI requirement), pass `-Elevated` (triggers a standard UAC prompt):
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1 -Elevated
```
Uninstall anytime:
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1
```

### Linux (X11 — experimental)
Install system dev headers first:
```sh
# Debian / Ubuntu
sudo apt-get update && sudo apt-get install -y clang pkg-config libx11-dev libxext-dev libxfixes-dev libpulse-dev

# Fedora
sudo dnf install -y clang pkgconf-pkg-config libX11-devel libXext-devel libXfixes-devel pulseaudio-libs-devel

# Arch
sudo pacman -S --needed clang pkgconf libx11 libxext libxfixes libpulse
```
Then build, install to `~/.local/bin/bloodvein`, and register XDG autostart:
```sh
git clone https://github.com/Tourettes99/bloodvein.git
cd bloodvein
chmod +x build.sh scripts/*.sh
./scripts/install.sh
```
Flags: `--no-autostart`, `--start`. Uninstall: `./scripts/uninstall.sh`.

### macOS (experimental)
Ensure Xcode Command Line Tools are installed (`xcode-select --install`), then:
```sh
git clone https://github.com/Tourettes99/bloodvein.git
cd bloodvein
chmod +x build.sh scripts/*.sh
./scripts/install-macos.sh
```
Verify the build & permissions:
```sh
~/.local/bin/bloodvein --list-windows
~/.local/bin/bloodvein --demo --frames 120
```
Pass `--with-launchagent` to write `~/Library/LaunchAgents/com.bloodvein.app.plist`. Uninstall: `./scripts/uninstall-macos.sh`.

---

## Manual Build & Test

**Windows:**
```powershell
.\build.ps1                    # auto-detects latest MSVC Build Tools & Windows SDK
blood check
blood test
```

**Linux / macOS:**
```sh
./build.sh                     # checks OS prerequisites and builds with --opt 3
blood check
blood test
```

---

## CLI Flags & Hotkeys

| Flag | Description |
|---|---|
| `--demo` | Synthetic 128 BPM beat preview (no audio device required) |
| `--all-windows` | Overlay all visible windows *(default on Windows)* |
| `--focus-only` | Overlay only the active foreground window |
| `--style <name>` | `arterial` (default) · `hemorrhage` · `subtle` |
| `--intensity <0.2-2.0>` | Multiplier for vein brightness and button pulse strength |
| `--no-border` | Disable Windows 11 `DWMWA_BORDER_COLOR` crimson border pulse |
| `--no-tray` | Disable Windows system tray blood-drop icon |
| `--list-windows` | Print detected windows, DPI, and caption button bounding boxes |
| `--probe-audio` | Probe live audio loopback capture and print band telemetry |
| `--frames <N>` | Render `N` frames and exit cleanly |
| `--version` / `-v` | Print version and exit |

**Global hotkeys (Windows):**
- `Ctrl+Alt+B` — Toggle veins ON/OFF
- `Ctrl+Alt+V` — Cycle style (`Arterial` → `Hemorrhage` → `Subtle`)
- `Ctrl+Alt+Q` — Quit cleanly and restore window borders

---

## Architecture (100% Pure Blood)

| File | Role |
|---|---|
| `package.blood` | Blood manifest declaring direct OS FFI symbols & per-OS links (`windows`, `linux`, `macos`) |
| `main.blood` | CLI parser & compile-time OS dispatch via `match std.os.target()` |
| `dsp.blood` | Shared 1024-pt Radix-2 FFT, Hann window, adaptive AGC, spectral-flux beat tracker, cardiac lub-dub pulse |
| `veins.blood` | Pre-baked Murray's-law vascular network, clearcoat Blinn-Phong normal shading, hollow button renderer |
| `win32.blood` | Direct Win32/DWM/GDI/OLE/OLEAUT bindings, `@repr(C)` structs, premultiplied BGRA helpers |
| `audio.blood` | Windows WASAPI loopback capture via `oleaut32!DispCallFunc` |
| `uia.blood` | Tier-1 pure Blood `IUIAutomation` exact button locator (EN/DA/DE/FR/ES/SV + fallback, 1/2/3 buttons, LTR/RTL) |
| `vision.blood` | Tier-2 pure Blood `BitBlt` 256-bin median-luminance glyph vision (dark/gray/light themes, Discord, modals, RTL) |
| `overlay.blood` | Windows Z-order overlay manager, fake-maximized overhang clamp, tray icon, hotkeys, DWM border pulse |
| `linux_backend.blood` | Experimental Linux X11 (`XFixes` click-through ARGB) + PulseAudio/PipeWire loopback backend |
| `macos_backend.blood` | Experimental macOS CoreGraphics/Accessibility permission probe + pure Blood DSP runner |
| `tests.blood` | Pure Blood unit tests (FFT isolation, UIA mapping/clamping, Tier-2 vision, readability & premul alpha invariants) |

---

## Troubleshooting

- **Windows — Admin windows don't show veins:** Windows UIPI prevents a non-admin process from placing overlays above elevated windows. Re-run `.\scripts\install.ps1 -Elevated` to run at `Highest` integrity via Task Scheduler.
- **Windows — Build can't find `legacy_stdio_definitions.lib`:** Install MSVC C++ Build Tools and Windows 10/11 SDK via Visual Studio Installer; `build.ps1` auto-detects them.
- **Linux — "Detected pure Wayland session":** Native Wayland compositors isolate windows and block arbitrary cross-app overlays. Log into an X11 session (`XFCE`, `KDE/X11`, `GNOME/X11`, `i3`, `bspwm`), and ensure a compositor (`picom`, `Mutter`, `KWin`) is active for 32-bit ARGB transparency.
- **macOS — Permission prompts:** Grant access under *System Settings → Privacy & Security → Accessibility* and *Screen Recording* when using window/capture features.

---

## License

[MIT](LICENSE) © 2026 Tourettes99
