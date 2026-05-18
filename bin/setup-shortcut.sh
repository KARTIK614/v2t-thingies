#!/bin/bash

# Path to the toggle script
TOGGLE_SCRIPT="$HOME/v2t-native/v2t-toggle.sh"

# Define the custom shortcut path
PATH_PREFIX="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings"
CUSTOM_PATH="$PATH_PREFIX/custom0/"

# Set the properties
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$CUSTOM_PATH name "Voice to Text"
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$CUSTOM_PATH command "$TOGGLE_SCRIPT"
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$CUSTOM_PATH binding "<Super>h"

# Add it to the list of custom keybindings
CURRENT_BINDINGS=$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings)

if [[ "$CURRENT_BINDINGS" == "@as []" ]]; then
    NEW_BINDINGS="['$CUSTOM_PATH']"
else
    # Check if it already exists
    if [[ "$CURRENT_BINDINGS" == *"$CUSTOM_PATH"* ]]; then
        echo "Shortcut already exists in list."
        NEW_BINDINGS="$CURRENT_BINDINGS"
    else
        NEW_BINDINGS="${CURRENT_BINDINGS%]*}, '$CUSTOM_PATH']"
    fi
fi

gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "$NEW_BINDINGS"

echo "Shortcut Super+H (Win+H) has been set to trigger Voice to Text."
