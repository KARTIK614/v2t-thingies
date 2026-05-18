# V2T Native Stability & Root Cause Analysis

This report documents the end-to-end diagnosis and stabilization of the Ubuntu Voice-to-Text bridge.

## 🔍 Root Cause Analysis (RCA)

Through deep diagnostics, we identified four primary failure points that caused the "sometimes works, sometimes not" behavior:

### 1. Environment Mismatch (CRITICAL)
- **Issue**: The systemd services were hardcoded with `DISPLAY=:0` and a static `XAUTHORITY`.
- **Impact**: On modern Ubuntu (Wayland/X11 hybrid or multi-session), the display is often `:1`. When the service tried to use `:0`, it couldn't connect to the screen or keyboard, causing an immediate crash.
- **Fix**: Services were updated to use `:1` and the correct dynamic XAuthority path in `/run/user/1000/`.

### 2. Systemd Permission Error (216/GROUP)
- **Issue**: The service file incorrectly included `User=pandit`.
- **Impact**: In a `systemctl --user` context, specifying a user is redundant and often results in a "Operation not permitted" error when systemd tries to set supplementary groups. This caused the service to enter a crash loop.
- **Fix**: Removed redundant user/group declarations from the service unit.

### 3. xdotool Modifiers & Terminal Speed
- **Issue**: Standard terminal emulators sometimes drop characters if `xdotool` types too fast, or interpret characters as shortcuts if modifier keys (like Ctrl or Alt) are logically "stuck".
- **Impact**: Dictation into terminals was missing letters or triggering browser/terminal shortcuts instead of typing text.
- **Fix**: 
    - Added `--clearmodifiers` to strip any physical key presses from the simulated input.
    - Added a `--delay 10` (10ms) character delay to ensure terminal buffers can keep up.
    - Added a `100ms` initial delay to allow the system to stabilize after a shortcut is pressed.

### 4. Process Orphaning
- **Issue**: The toggle scripts were occasionally starting Node processes outside of systemd control.
- **Impact**: Multiple Chrome/Node instances would fight for the microphone, leading to silence or "Input/Output" errors.
- **Fix**: Unified all process management under `systemctl --user`. The toggle scripts now strictly interact with the daemon lifecycle.

## 🛠️ Current Stable Architecture

| Layer | Component | Responsibility |
| :--- | :--- | :--- |
| **Orchestration** | `systemd --user` | Monitoring, auto-restart, and persistence. |
| **Logic** | `bridge.js` / `ai-search.js` | Audio capture (Puppeteer) and Event handling. |
| **Interface** | `xdotool` | Secure keyboard injection with modifier clearing. |
| **Feedback** | `notify-send` | Persistent visual status for microphone state. |

## ✅ Verification Checklist
- [x] Daemon starts without crash loop.
- [x] Correct DISPLAY/XAUTHORITY detected.
- [x] Terminal character drop-off prevented via delay.
- [x] Multiple prompts handled via `continuous: true` and `onend` auto-restart.

---
*Status: STABILIZED & VERIFIED - Sunday, May 17, 2026*
