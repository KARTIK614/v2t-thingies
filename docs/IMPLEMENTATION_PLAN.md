# V2T Native: Reliability & Safety Implementation Plan

This plan outlines the deep integration of recommended solutions to solve edge cases in the Ubuntu Voice-to-Text and AI Search tools.

## 🛠️ Phase 1: Robust System Integration (Shell Layer)
*Objective: Ensure the environment is safe before the engine starts.*

### 1.1 Network Pre-flight Check
- **Tool**: `nmcli`
- **Action**: Update `v2t-toggle.sh` and `search-toggle.sh` to check connectivity. If `nmcli connectivity` is not `full`, abort start and send a notification.

### 1.2 Audio Device Enforcement
- **Tool**: `pactl`
- **Action**: 
    - At start: Identify the current default source, then set the best microphone as default.
    - At stop: Restore the original default source.

### 1.3 Singleton Enforcement (flock)
- **Tool**: `flock`
- **Action**: Wrap the toggle logic in a file lock to prevent race conditions from rapid shortcut presses.

---

## 🧠 Phase 2: Engine Intelligence (Node.js Layer)
*Objective: Make the bridge smart enough to handle real-world distractions.*

### 2.1 Focus-Locked Typing
- **Logic**: 
    - When `bridge.js` receives a "Start" event, it records the `active_window_id` using `xdotool getactivewindow`.
    - Before typing results, it re-checks the current window ID. 
    - If they don't match, it buffers the text and sends a notification: "Focus shifted. Text held."

### 2.2 Silence & Mute Detection
- **Logic**: Use the Web Audio API inside the Puppeteer page to monitor volume levels. If levels are 0 while `recognition.onstart` is active, notify the user: "Mic appears silent/muted."

### 2.3 Inactivity Heartbeat (Auto-Stop)
- **Logic**: Implement a 5-minute timer. Every time a "Final" result is received, reset the timer. If it expires, trigger the `systemctl stop` command automatically.

---

## ⌨️ Phase 3: Input Reliability (X11 Layer)
*Objective: Ensure perfect terminal compatibility.*

### 3.1 Advanced Modifier Clearing
- **Logic**: Update `typeText` to use a more aggressive `xdotool key --clearmodifiers` sequence before the actual string injection to ensure no "sticky" keys interfere.

### 3.2 Dynamic Latency Batching
- **Logic**: If the time between "Final" results is > 2 seconds, switch to batching mode to avoid the "stuttering" effect in high-latency network conditions.

---

## 🎼 Phase 4: Feedback & Polishing
*Objective: Native-feeling sensory feedback.*

### 4.1 Auditory Cues
- **Tool**: `paplay`
- **Action**: Add short system beeps (`/usr/share/sounds/freedesktop/stereo/message.oga`) for Start/Stop events.

---

## 📝 Implementation Workflow
1. **Script Updates**: Modify `v2t-toggle.sh` and `search-toggle.sh`.
2. **Bridge Logic**: Update `bridge.js` with Focus-Lock and Heartbeat.
3. **Search Logic**: Update `ai-search.js` with Network/Audio guards.
4. **Validation**: Test each edge case (unplug internet, switch windows, leave mic open).

---
*Created by Gemini CLI - Sunday, May 17, 2026*
