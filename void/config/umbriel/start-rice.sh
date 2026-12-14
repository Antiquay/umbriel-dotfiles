#!/usr/bin/env bash
set -eu
export PATH="$HOME/.local/bin:$HOME/.local/share/flatpak/exports/bin:$PATH"

if ! pgrep -u "$(id -u)" -x pipewire >/dev/null; then
    pipewire &
fi

config="${XDG_CONFIG_HOME:-$HOME/.config}"
state="${XDG_STATE_HOME:-$HOME/.local/state}/umbriel"
if command -v noctalia >/dev/null && ! noctalia msg color-scheme-get >/dev/null 2>&1; then
    noctalia &
fi
waybar -c "$config/waybar/config.jsonc" -s "$config/waybar/style.css" &

image="$HOME/Pictures/wallpapers/deep-forest-with-wooden-stairs.png"
for selection in "$state/wallpaper" "$state/animated-wallpaper"; do
    if [[ -s "$selection" ]] && IFS= read -r saved < "$selection" && [[ -r "$saved" ]]; then
        image=$saved
        break
    fi
done
if [[ ! -r $image ]]; then
    image="$HOME/Pictures/wallpapers/CMatrix.png"
fi
exec "$config/umbriel/animated-wallpaper.sh" "$image"
