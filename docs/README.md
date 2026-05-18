# V2T Native: Ubuntu Voice-to-Text & AI Search

This project implements a system-wide, high-accuracy voice-to-text bridge and an AI-powered voice search for Ubuntu, using the Chrome Web Speech engine.

## 🚀 Features

1.  **System-wide Dictation**: Transcribes your voice and "types" it into any active application (Terminal, VS Code, Browser, Gemini CLI, etc.).
2.  **AI Voice Search**: Transcribes your query and automatically opens a Google Search tab in your default Chrome profile.
3.  **Clipboard History (Win+V)**: Provides a persistent history of your clipboard, replicating the Windows experience using `CopyQ`.
4.  **Persistent Daemons**: Both services run as `systemd` user services, ensuring they are always ready and restart automatically.
5.  **Visual Feedback**: Persistent desktop notifications let you know exactly when the microphone is active and which service is running.

## ⌨️ Shortcuts

| Feature | Shortcut | Behavior |
| :--- | :--- | :--- |
| **Voice-to-Text** | `Ctrl + F1` | **Toggle**: Press once to start (persistent), press again to stop. |
| **AI Voice Search** | `Ctrl + Alt + S` | **Toggle**: Press once to start (persistent), press again to stop. |
| **Clipboard History**| `Win + Z` | **Toggle**: Shows/Hides your clipboard history. |

## 🛠️ Implementation Details

### Architecture
- **Engine**: Headless Google Chrome (via `puppeteer-core`). Leveraging Chrome's native `webkitSpeechRecognition` for cloud-grade accuracy.
- **Input Simulation**: `xdotool` is used to inject text into the system keyboard buffer. The `--clearmodifiers` flag is used to ensure compatibility with terminal environments.
- **Service Management**: Managed via `systemd` (User session).
  - Service 1: `v2t-bridge.service`
  - Service 2: `v2t-search.service`

### File Structure (`~/v2t-native/`)
- `bridge.js`: Main logic for dictation.
- `ai-search.js`: Main logic for voice searching.
- `v2t-toggle.sh` / `search-toggle.sh`: Shell scripts triggered by GNOME shortcuts to toggle the daemons.
- `v2t-bridge.service` / `v2t-search.service`: Systemd unit files.

## 🔧 Troubleshooting

### Not typing in Terminal?
The bridge uses `xdotool`. If it doesn't type into your terminal, ensure the terminal window has focus. We use the `--clearmodifiers` flag to ensure that your physical key presses (like holding Ctrl during the shortcut) don't interfere with the simulated typing.

### Check Service Status
```bash
# Check if dictation is running
systemctl --user status v2t-bridge

# Check if search is running
systemctl --user status v2t-search

# View real-time logs
journalctl --user -u v2t-bridge -f
```

---
*Created by Gemini CLI - Sunday, May 17, 2026*
