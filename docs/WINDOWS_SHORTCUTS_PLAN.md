# Windows-to-Ubuntu Shortcut Replication Plan

This document outlines the implementation steps to map familiar Windows "Win" (Super) key shortcuts to the Ubuntu GNOME environment.

## 📋 Shortcut Mapping Table

| Feature | Windows Key | Ubuntu Default | Recommended Change |
| :--- | :--- | :--- | :--- |
| **File Explorer** | `Win + E` | (None) | Map to `nautilus` |
| **Show Desktop** | `Win + D` | `Ctrl+Super+D` | Map to `Win+D` |
| **Run Dialog** | `Win + R` | `Alt+F2` | Map to `Win+R` |
| **Task View** | `Win + Tab` | `Super+Tab` | Map to `Overview` |
| **Snipping Tool** | `Win+Shift+S`| `PrintScreen` | Map to `Win+Shift+S` |
| **Emoji Picker** | `Win + .` | `Ctrl+.` | Map to `Win+.` |
| **Clipboard History**| `Win + V` | (None) | Install `CopyQ` + Map `Win+V` |

---

## 🛠️ Implementation Steps

### Phase 1: Native GNOME Remapping
We will use `gsettings` to redirect existing GNOME features to Windows-style keys.

```bash
# 1. File Explorer (Win+E)
gsettings set org.gnome.settings-daemon.plugins.media-keys home "['<Super>e']"

# 2. Show Desktop (Win+D)
gsettings set org.gnome.desktop.wm.keybindings show-desktop "['<Super>d']"

# 3. Run Dialog (Win+R)
gsettings set org.gnome.desktop.wm.keybindings panel-run-dialog "['<Super>r']"

# 4. Snipping Tool (Win+Shift+S)
gsettings set org.gnome.shell.keybindings show-screenshot-ui "['<Super><Shift>s']"

# 5. Emoji Picker (Win+.)
gsettings set org.freedesktop.ibus.panel.emoji hotkey "['<Super>period']"
```

### Phase 2: Advanced Features (Clipboard History)
Ubuntu does not have a built-in clipboard history manager like Windows 10/11. We recommend **CopyQ**.

1.  **Install**: `sudo apt install copyq -y`
2.  **Toggle Shortcut**:
    *   Open **Settings** > **Keyboard** > **View and Customize Shortcuts** > **Custom Shortcuts**.
    *   Add: `Name: Clipboard Manager`, `Command: copyq show`, `Shortcut: Super+V`.

---

## 🚀 Execution Strategy
1.  **Safety**: Verify each command before execution to ensure it doesn't conflict with critical workflows.
2.  **Automation**: I will provide a single `apply-shortcuts.sh` script to automate all native remappings.
3.  **Persistence**: These settings are stored in the user database and will persist across reboots.

---
*Created by Gemini CLI - Monday, May 18, 2026*
