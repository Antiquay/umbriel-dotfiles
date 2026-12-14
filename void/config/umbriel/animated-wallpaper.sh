#!/usr/bin/env bash
set -eu

state="${XDG_STATE_HOME:-$HOME/.local/state}/umbriel"
namespace=umbriel-animation
image=$1
if command -v awww >/dev/null; then
    client=awww
else
    client=swww
fi
daemon="${client}-daemon"

if [[ ! -r "$image" ]]; then
    printf 'Cannot read wallpaper: %s\n' "$image" >&2
    exit 1
fi

if ! "$client" query -n "$namespace" >/dev/null 2>&1; then
    "$daemon" --namespace "$namespace" --no-cache &
fi
for attempt in {1..25}; do
    if "$client" query -n "$namespace" >/dev/null 2>&1; then
        "$client" img -n "$namespace" --transition-type none "$image"
        mkdir -p "$state"
        printf '%s\n' "$image" > "$state/wallpaper"
        exit 0
    fi
    sleep 0.1
done
notify-send "Wallpaper" "Could not start $daemon"
exit 1
