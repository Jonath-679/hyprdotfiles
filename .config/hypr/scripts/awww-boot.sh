#!/usr/bin/env bash

if [ "$1" != "--no-delay" ]; then
    sleep 3.0
fi

WALLPAPER=$(grep '^wallpaper =' ~/.config/waypaper/config.ini | cut -d '=' -f 2 | xargs)
WALLPAPER="${WALLPAPER/#\~/$HOME}"

if [ -f "$WALLPAPER" ]; then
    echo "Wallpaper found: applying animation..."
    awww img "$WALLPAPER" \
        --transition-type center \
        --transition-fps 60 \
        --transition-duration 2.0 \
        --transition-step 60
else
    echo "Error: bash could not find wallpaper..."
fi

