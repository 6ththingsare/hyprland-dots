#!/bin/bash

# Папка с вашими обоями
WALLPAPER_DIR="$HOME/Загрузки/lonely-night.jpg"

# Выбираем случайную картинку
WALLPAPER=$(find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.png" -o -iname "*.jpeg" -o -iname "*.webp" \) | shuf -n 1)

# 1. Меняем обои с плавной анимацией (эффект круга от центра)
swww img "$WALLPAPER" \
    --transition-type grow \
    --transition-pos 0.5,0.5 \
    --transition-step 90 \
    --transition-fps 60

# 2. Генерируем новую цветовую схему под эти обои
# (Matugen автоматически обновит шаблоны для Waybar, Kitty, Rofi и т.д., если они настроены)
matugen image "$WALLPAPER"

# 3. Перезагружаем панель и уведомления, чтобы применились новые цвета
killall -SIGUSR2 waybar # мягкая перезагрузка Waybar без мерцания
swaync-client -rs       # перезагрузка стилей центра уведомлений (если используете swaync)
