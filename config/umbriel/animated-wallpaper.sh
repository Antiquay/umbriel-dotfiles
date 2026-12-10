#!/usr/bin/env bash
set -eu

state="${XDG_STATE_HOME:-$HOME/.local/state}/umbriel/animated-wallpaper"
namespace=umbriel-animation
image=$1
if [[ "$image" != *.gif && "$image" != *.GIF ]]; then
    noctalia msg wallpaper-set "$image"
    noctalia msg config-set wallpaper.enabled true
    awww kill -n "$namespace" >/dev/null 2>&1 || true
    if [[ -f "$state" ]]; then : > "$state"; fi
    exit
fi
if ! awww query -n "$namespace" >/dev/null 2>&1; then
    awww-daemon --namespace "$namespace" --no-cache &
fi
for attempt in {1..25}; do
    if awww query -n "$namespace" >/dev/null 2>&1; then
        awww img -n "$namespace" --transition-type none "$image"
        noctalia msg config-set wallpaper.enabled false
        mkdir -p "${state%/*}"
        printf '%s\n' "$image" > "$state"
        exit
    fi
    sleep 0.1
done
notify-send "Wallpaper" "Could not start animated wallpapers"
exit 1
