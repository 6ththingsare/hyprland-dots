#!/bin/bash

STATE_FILE="$HOME/.config/waybar/.pos_state"
CURRENT=$(cat "$STATE_FILE" 2>/dev/null || echo "top")

case "$CURRENT" in
    "top")    NEXT="right" ;;
    "right")  NEXT="bottom" ;;
    "bottom") NEXT="left" ;;
    "left")   NEXT="top" ;;
    *)        NEXT="top" ;;
esac

echo "$NEXT" > "$STATE_FILE"

# Убиваем только сам процесс waybar, не трогая скрипт
killall -9 waybar 2>/dev/null
sleep 0.2

if [ "$NEXT" == "left" ] || [ "$NEXT" == "right" ]; then
    sed -i "s/\"position\": \"[^\"]*\"/\"position\": \"$NEXT\"/" "$HOME/.config/waybar/config-vert.jsonc"
    waybar -c "$HOME/.config/waybar/config-vert.jsonc" -s "$HOME/.config/waybar/style-vert.css" >/dev/null 2>&1 &
else
    sed -i "s/\"position\": \"[^\"]*\"/\"position\": \"$NEXT\"/" "$HOME/.config/waybar/config.jsonc"
    waybar -c "$HOME/.config/waybar/config.jsonc" -s "$HOME/.config/waybar/style.css" >/dev/null 2>&1 &
fi
disown
