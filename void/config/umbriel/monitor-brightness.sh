#!/usr/bin/env bash
set -euo pipefail

case ${1:-} in
    -10|10) step=$1 ;;
    *) exit 2 ;;
esac

output=DP-1
exec 9>"${XDG_RUNTIME_DIR:?}/umbriel-monitor-brightness.lock"
flock 9

effects=$(umbriel effects)
preset=$(awk -F '\t' -v owner="output $output" '$1 == owner && $2 == "screen" {print $3; exit}' <<< "$effects")
level=100
if [[ $preset =~ ^brightness-([3-9]0)$ ]]; then
    level=${BASH_REMATCH[1]}
fi

next=$((level + step))
if (( next < 30 || next > 100 )); then
    exit 0
fi
if (( next == 100 )); then
    umbriel msg effect-screen-reset "$output"
else
    umbriel msg effect-screen-set "brightness-$next" --output "$output"
fi
