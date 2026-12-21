#!/usr/bin/env bash

song_info=$(playerctl metadata --format '{{title}}      {{artist}}' 2>/dev/null)

if [ -n "$song_info" ]; then
    echo "$song_info"
else
    echo "No hay ninguna pista de audio en reproducción"
fi 

