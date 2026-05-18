#!/bin/bash

# Path to the scripts
PATH_PREFIX="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings"
CUSTOM2_PATH="$PATH_PREFIX/custom2/"

# 1. Add Clipboard History Shortcut (Win+Z)
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$CUSTOM2_PATH name "Clipboard History"
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$CUSTOM2_PATH command "copyq toggle"
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$CUSTOM2_PATH binding "<Super>z"

# 2. Update the list of custom keybindings
CURRENT_BINDINGS=$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings)

if [[ "$CURRENT_BINDINGS" == "@as []" ]]; then
    NEW_BINDINGS="['$CUSTOM2_PATH']"
else
    if [[ "$CURRENT_BINDINGS" != *"$CUSTOM2_PATH"* ]]; then
        # Append the new path to the array
        NEW_BINDINGS="${CURRENT_BINDINGS%]*}, '$CUSTOM2_PATH']"
    else
        NEW_BINDINGS="$CURRENT_BINDINGS"
    fi
fi

gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "$NEW_BINDINGS"

# 3. Start CopyQ in the background if it's not running
if ! pgrep -x "copyq" > /dev/null; then
    copyq &
fi

echo "Clipboard History shortcut (Win+Z) has been set up and CopyQ is running."
