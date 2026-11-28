#!/bin/bash

WALL_DIR="/home/ruslanchik228/Изображения/wallpapers"
CACHE_DIR="$HOME/.cache/wall-slant"
mkdir -p "$CACHE_DIR"

export MAGICK_THREAD_LIMIT=1
export MAGICK_MEMORY_LIMIT=256MiB

# Узнаём текущие обои, чтобы сфокусировать их по центру при открытии
CURRENT_WALL=$(swww query 2>/dev/null | grep -oP 'image: \K.*' | head -n 1)

# Подготавливаем кэш (первые 30 картинок)
find "$WALL_DIR" -maxdepth 3 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | sort | head -n 30 | while read -r img; do
    hash=$(echo -n "$img" | md5sum | cut -d' ' -f1)
    thumb="$CACHE_DIR/$hash.png"
    if [ ! -f "$thumb" ]; then
        nice -n 19 magick "$img" -thumbnail 260x380^ -gravity center -extent 260x380 \
            \( -size 260x380 xc:none -fill white -draw "polygon 55,0 260,0 205,380 0,380" \) \
            -alpha set -compose DstIn -composite \
            -stroke "#ff3b3b" -strokewidth 3 -fill none -draw "polygon 56,1 258,1 204,379 2,379" \
            "$thumb" 2>/dev/null
    fi
done

# Запускаем Rofi с фокусом на текущих обоях
SELECTED=$(find "$WALL_DIR" -maxdepth 3 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | sort | head -n 30 | while read -r img; do
    hash=$(echo -n "$img" | md5sum | cut -d' ' -f1)
    thumb="$CACHE_DIR/$hash.png"
    [ -f "$thumb" ] && echo -en "$img\0icon\x1f$thumb\n"
done | rofi -dmenu -show-icons -select "$CURRENT_WALL" -theme ~/.config/rofi/wallpaper.rasi)

if [ -n "$SELECTED" ] && [ -f "$SELECTED" ]; then
    TYPES=("wipe" "wave" "grow" "outer")
    RAND_TYPE=${TYPES[$RANDOM % ${#TYPES[@]}]}
    RAND_ANGLE=$((RANDOM % 360))

    swww img "$SELECTED" \
        --transition-type "$RAND_TYPE" \
        --transition-angle "$RAND_ANGLE" \
        --transition-wave 40,20 \
        --transition-step 255 \
        --transition-fps 60 \
        --transition-duration 1.2 \
        --transition-bezier .43,1.19,1,.4
fi
