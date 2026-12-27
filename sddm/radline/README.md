# radline — SDDM 0.21 (Qt6) Theme

Machined industrial telemetry SDDM theme for Arch Linux (`sddm` 0.21+ / Qt6), featuring a sculpted 3D signal-red structural bulkhead between a 70% dark instrument bay and a 30% milled white authentication faceplate.

## Features
- **3D Sculpted Signal-Red Bulkhead (`StructuralRail.qml`):** Stepped, chamfered, double-walled machined red block with extruded depth, warm anodized bevel highlights, interlocking trapezoidal locking pocket, CNC-milled diagonal grip louvers, cast ambient occlusion onto the white plate, and a live sliding mechanical latch.
- **Top-Bar Session Selector (`TelemetryCanvas.qml` & `SessionMenu.qml`):** Compact machined `ENV` switch mounted in the top header beside `NODE // HOSTNAME` with a downward-expanding cartridge menu.
- **Dual-Hierarchy Chrono & Date Bay:** Dominant light-weight clock + 3D beveled red `:SS` block paired below the stepped divider rail with an inverted stark-white weekday badge (`THU`) and a bordered dark-anodized date plate (`YYYY.MM.DD | WK XX`).
- **Milled Stark-White Auth Faceplate (`AuthPanel.qml`):** 2-pass embossed panel seams, raised 3D operator cartridges (scales automatically from 1 to 3+ users), recessed passkey cavity, and a 3D mechanical `AUTHENTICATE` actuator.
- **Zero Extra Dependencies:** Pure `QtQuick` + `QtQuick.Layouts` only.

## Keyboard Shortcuts
- `Enter` — Authenticate / Login
- `Tab` / `Shift+Tab` — Cycle session (Hyprland, Plasma, etc.)
- `Ctrl+Tab` / `Ctrl+Shift+Tab` (or `↑` / `↓`) — Cycle user account
- `Esc` — Clear password field & close session menu

## Installation (Arch Linux)
1. Replace any previous version and extract into `/usr/share/sddm/themes/`:
   ```bash
   sudo rm -rf /usr/share/sddm/themes/radline
   sudo unzip radline-sddm.zip -d /usr/share/sddm/themes/
   ```
2. Preview immediately in Qt6 test mode:
   ```bash
   sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/radline
   ```
3. Ensure `/etc/sddm.conf.d/10-theme.conf` has:
   ```ini
   [Theme]
   Current=radline
   ```
