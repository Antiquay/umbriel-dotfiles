#!/usr/bin/env bash
set -eu

shopt -s nullglob nocaseglob
images=("$HOME/Pictures/wallpapers"/*.{jpg,jpeg,png,webp,gif,bmp,avif})
(( ${#images[@]} )) || exit 0
index=$(
    for image in "${images[@]}"; do
        name=${image##*/}
        printf '%s\0icon\x1f%s\n' "${name%.*}" "$image"
    done | rofi -dmenu -show-icons -no-custom -format i -p 'Wallpaper'
) || exit 0
if [[ "$index" =~ ^[0-9]+$ ]] && (( index < ${#images[@]} )); then
    exec "$(dirname -- "$0")/animated-wallpaper.sh" "${images[index]}"
fi
