#!/bin/bash

# Path to the scripts
PATH_PREFIX="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings"

# 1. Update existing V2T Shortcut to Ctrl+F1
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$PATH_PREFIX/custom0/ binding "<Control>F1"

# 2. Add AI Voice Search Shortcut (Ctrl+Alt+S)
CUSTOM1_PATH="$PATH_PREFIX/custom1/"
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$CUSTOM1_PATH name "AI Voice Search"
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$CUSTOM1_PATH command "node /home/pandit/v2t-native/ai-search.js"
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$CUSTOM1_PATH binding "<Control><Alt>s"

# Update list
CURRENT_BINDINGS=$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings)

if [[ "$CURRENT_BINDINGS" == "@as []" ]]; then
    NEW_BINDINGS="['$CUSTOM1_PATH']"
else
    if [[ "$CURRENT_BINDINGS" != *"$CUSTOM1_PATH"* ]]; then
        NEW_BINDINGS="${CURRENT_BINDINGS%]*}, '$CUSTOM1_PATH']"
    else
        NEW_BINDINGS="$CURRENT_BINDINGS"
    fi
fi

gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "$NEW_BINDINGS"

echo "Shortcuts updated:"
echo "Voice-to-Text: Ctrl+F1"
echo "AI Voice Search: Ctrl+Alt+S"
