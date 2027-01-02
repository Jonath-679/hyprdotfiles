#!/bin/bash

sleep 1.0
COLOR=$(hyprpicker)

if [ -n "$COLOR" ]; then
    echo -n "$COLOR" | wl-copy
    notify-send "Hyprpicker" "$COLOR" \
        -i "$HOME/.local/share/icons/hyprpicker.jpg" \
        -h string:x-canonical-private-synchronous:hyprpicker
fi

