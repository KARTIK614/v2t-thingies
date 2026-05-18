#!/bin/bash
export DISPLAY=:1
export XAUTHORITY=/run/user/1000/gdm/Xauthority
# Ensure copyq is running
if ! pgrep -x "copyq" > /dev/null; then
    copyq &
    sleep 1
fi
copyq show
