#!/bin/bash

# Path to the service file
SERVICE_NAME="v2t-bridge.service"
LOCK_FILE="/tmp/v2t-bridge.lock"

# Singleton Enforcement using flock
exec 200>$LOCK_FILE
if ! flock -n 200; then
    echo "Another toggle is in progress. Please wait."
    exit 1
fi

# Function to play auditory cues
play_cue() {
    # message.oga is a standard freedesktop sound
    canberra-gtk-play -i "$1" &>/dev/null &
}

# 1. Check Network Connectivity
CONN=$(nmcli networking connectivity check)
if [[ "$CONN" != "full" && "$CONN" != "portal" ]]; then
    notify-send -u critical "Voice to Text" "Network Error: No Internet connection."
    exit 1
fi

if systemctl --user is-active --quiet "$SERVICE_NAME"; then
    echo "Stopping Voice to Text Service..."
    systemctl --user stop "$SERVICE_NAME"
    # Restore original audio source logic could go here if we tracked it
    notify-send "Voice to Text" "Daemon Stopped"
    play_cue "message-new-instant"
else
    # 2. Audio Device Enforcement (Optional but recommended)
    # Ensure the USB mic is default if available
    USB_MIC="alsa_input.usb-Generic_AB13X_USB_Audio_20210926172016-00.mono-fallback"
    if pactl list short sources | grep -q "$USB_MIC"; then
        pactl set-default-source "$USB_MIC"
    fi

    echo "Starting Voice to Text Service..."
    systemctl --user start "$SERVICE_NAME"
    play_cue "message-new-instant"
fi
