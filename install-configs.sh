#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
config="$HOME/.config"
if [[ ${XDG_CONFIG_HOME:-$config} != "$config" ]]; then
    printf 'This installer expects XDG_CONFIG_HOME to be %s.\n' "$config" >&2
    exit 1
fi

if (( EUID == 0 )); then
    printf 'Run this script as your regular user.\n' >&2
    exit 1
fi

for command in umbriel noctalia waybar foot fish rofi awww awww-daemon python3 fc-match; do
    command -v "$command" >/dev/null || {
        printf 'Missing %s. Install the dependencies in README.md first.\n' "$command" >&2
        exit 1
    }
done

if ! command -v helium >/dev/null && ! command -v helium-browser >/dev/null; then
    printf 'Missing Helium. Install the packages from README.md first.\n' >&2
    exit 1
fi

ID=
if [[ -r /etc/os-release ]]; then source /etc/os-release; fi

if [[ $(fc-match -f '%{family}' 'BlexMono Nerd Font') != 'BlexMono Nerd Font' ]]; then
    if [[ ${ID:-} == nixos ]]; then
        printf 'BlexMono Nerd Font is missing. Apply the NixOS module first.\n' >&2
        exit 1
    fi
    archive=$(mktemp)
    trap 'unlink -- "$archive"' EXIT
    curl -fsSL 'https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/IBMPlexMono.tar.xz' -o "$archive"
    fonts="$HOME/.local/share/fonts/BlexMono"
    mkdir -p "$fonts"
    bsdtar -xf "$archive" -C "$fonts" --include '*NerdFont-*.ttf'
    fc-cache "$fonts"
fi

mkdir -p "$HOME/.backups"
backup=$(mktemp -d "$HOME/.backups/umbriel-rice.XXXXXXXX")
install_file() {
    local source=$1 destination=$2 relative=$3
    if [[ -e "$destination" || -L "$destination" ]]; then
        mkdir -p "$backup/$(dirname -- "$relative")"
        cp -a -- "$destination" "$backup/$relative"
    fi
    mkdir -p "$(dirname -- "$destination")"
    if [[ -x "$source" ]]; then
        install -m755 -- "$source" "$destination"
    else
        install -m644 -- "$source" "$destination"
    fi
}

while IFS= read -r -d '' source; do
    relative=${source#"$repo/config/"}
    install_file "$source" "$config/$relative" ".config/$relative"
done < <(find "$repo/config" -type f -print0)

helium_preferences="$config/net.imput.helium/Default/Preferences"
if [[ ! -e "$helium_preferences" && ! -L "$helium_preferences" ]]; then
    install -Dm600 "$repo/helium/preferences.json" "$helium_preferences"
else
    printf 'Existing Helium profile kept. The bundled preferences are for a fresh profile.\n'
fi

wallpapers="$HOME/Pictures/wallpapers"
for source in "$repo"/wallpapers/*; do
    install_file "$source" "$wallpapers/${source##*/}" "Pictures/wallpapers/${source##*/}"
done
python3 - "$config/noctalia/umbriel-rice.toml" "$wallpapers" <<'PY'
from pathlib import Path
import json
import sys
config = Path(sys.argv[1])
config.write_text(config.read_text().replace('"@WALLPAPERS@"', json.dumps(sys.argv[2], ensure_ascii=False)))
PY

umbriel config validate -c "$config/umbriel/config.toml"
noctalia config validate "$config/noctalia/umbriel-rice.toml"
foot --check-config -c "$config/foot/foot.ini"
printf 'Installed. Existing files backed up to %s\nSelect Umbriel at login.\n' "$backup"
