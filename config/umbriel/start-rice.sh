#!/usr/bin/env bash
set -eu

config="${XDG_CONFIG_HOME:-$HOME/.config}"
state="${XDG_STATE_HOME:-$HOME/.local/state}/umbriel"
mkdir -p "$state"
if ! noctalia msg color-scheme-get >/dev/null 2>&1; then
    noctalia &
fi
waybar -c "$config/umbriel/waybar.jsonc" -s "$config/umbriel/waybar.css" &
bash "$config/umbriel/watch-bar.sh" &
if [[ ! -e "$state/wallpaper-initialized" ]]; then
    for attempt in {1..30}; do
        if noctalia msg wallpaper-set "$HOME/Pictures/wallpapers/CMatrix.png" >/dev/null 2>&1; then
            touch "$state/wallpaper-initialized"
            break
        fi
        sleep 0.2
    done
fi

if [[ -s "$state/animated-wallpaper" ]]; then
    IFS= read -r animation < "$state/animated-wallpaper"
    for attempt in {1..30}; do
        if noctalia msg color-scheme-get >/dev/null 2>&1; then
            "$config/umbriel/animated-wallpaper.sh" "$animation"
            break
        fi
        sleep 0.2
    done
fi
