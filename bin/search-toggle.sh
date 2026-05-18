#!/bin/bash

# Path to the service file
SERVICE_NAME="v2t-search.service"
LOCK_FILE="/tmp/v2t-search.lock"

# Singleton Enforcement using flock
exec 200>$LOCK_FILE
if ! flock -n 200; then
    exit 1
fi

play_cue() {
    canberra-gtk-play -i "$1" &>/dev/null &
}

# 1. Check Network Connectivity
CONN=$(nmcli networking connectivity check)
if [[ "$CONN" != "full" && "$CONN" != "portal" ]]; then
    notify-send -u critical "AI Voice Search" "Network Error: No Internet connection."
    exit 1
fi

if systemctl --user is-active --quiet "$SERVICE_NAME"; then
    echo "Stopping AI Search Service..."
    systemctl --user stop "$SERVICE_NAME"
    play_cue "message-new-instant"
else
    # Ensure USB mic is default
    USB_MIC="alsa_input.usb-Generic_AB13X_USB_Audio_20210926172016-00.mono-fallback"
    if pactl list short sources | grep -q "$USB_MIC"; then
        pactl set-default-source "$USB_MIC"
    fi

    echo "Starting AI Search Service..."
    systemctl --user start "$SERVICE_NAME"
    play_cue "message-new-instant"
fi
