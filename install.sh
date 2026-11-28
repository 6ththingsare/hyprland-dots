#!/bin/bash

REPO_URL="https://github.com/6ththingsare/hyprland-dots/tree/master"
TEMP_DIR="/tmp/hyprland-dots-install"

echo "==> Клонируем конфиги..."
rm -rf "$TEMP_DIR"
git clone --depth=1 "$REPO_URL" "$TEMP_DIR" || { echo "Ошибка: установи git!"; exit 1; }

mkdir -p "$HOME/.config"

for dir in "$TEMP_DIR/config/"*; do
    name=$(basename "$dir")
    if [ -d "$HOME/.config/$name" ]; then
        echo "==> Делаем бэкап старого ~/.config/$name -> ~/.config/$name.bak"
        rm -rf "$HOME/.config/$name.bak"
        mv "$HOME/.config/$name" "$HOME/.config/$name.bak"
    fi
    echo "==> Устанавливаем $name..."
    cp -r "$dir" "$HOME/.config/"
    find "$HOME/.config/$name" -type f -exec sed -i "s|/home/ruslanchik228|$HOME|g" {} + 2>/dev/null
done

if [ -d "$TEMP_DIR/wallpapers" ]; then
    echo "==> Копируем обои в ~/wallpapers..."
    mkdir -p "$HOME/wallpapers"
    cp -r "$TEMP_DIR/wallpapers/"* "$HOME/wallpapers/"
fi

rm -rf "$TEMP_DIR"

echo "==> Применяем конфиг и перезапускаем панели..."
hyprctl reload 2>/dev/null
killall waybar 2>/dev/null && nohup waybar >/dev/null 2>&1 &
killall swaync 2>/dev/null && nohup swaync >/dev/null 2>&1 &

echo "==> Готово! Конфиг установлен и применён."
