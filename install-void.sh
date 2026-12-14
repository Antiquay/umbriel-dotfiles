#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
if [[ ${1:-} == --help ]]; then
    printf 'Usage: %s [--configs-only|--fonts-only]\n' "$0"
    exit 0
fi
if [[ $# -gt 1 || ( $# -eq 1 && $1 != --configs-only && $1 != --fonts-only ) ]]; then
    printf 'Usage: %s [--configs-only|--fonts-only]\n' "$0" >&2
    exit 2
fi
if (( EUID == 0 )); then
    printf 'Run as your regular user. The installer uses sudo for system packages and services.\n' >&2
    exit 1
fi

scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
config="$HOME/.config"
state="${XDG_STATE_HOME:-$HOME/.local/state}/umbriel"
apps="$HOME/.local/share/applications"
bin="$HOME/.local/bin"
wallpapers="$HOME/Pictures/wallpapers"
failures=()

report_failure() {
    failures+=("$1")
    printf 'Could not complete %s. See output above.\n' "$1" >&2
}

install_configs() {
    if [[ ${XDG_CONFIG_HOME:-$config} != "$config" ]]; then
        printf 'The Umbriel keybindings expect XDG_CONFIG_HOME to be %s.\n' "$config" >&2
        return 1
    fi
    mkdir -p "$config" "$HOME/.backups" "$wallpapers" "$state"
    backup=$(mktemp -d "$HOME/.backups/umbriel-void.XXXXXXXX")

    mkdir -p "$scratch/config"
    for directory in fish gtk-3.0 gtk-4.0 noctalia xkb; do
        if [[ -d "$repo/config/$directory" ]]; then
            rsync -a "$repo/config/$directory/" "$scratch/config/$directory/"
        fi
    done
    rsync -a "$repo/void/config/" "$scratch/config/"
    python3 - "$scratch/config/noctalia/umbriel-rice.toml" "$wallpapers" <<'PYTHON'
import json
from pathlib import Path
import sys

config = Path(sys.argv[1])
config.write_text(config.read_text().replace('"@WALLPAPERS@"', json.dumps(sys.argv[2])))
PYTHON
    if command -v umbriel >/dev/null; then
        umbriel config validate -c "$scratch/config/umbriel/config.toml"
    fi
    if command -v foot >/dev/null; then
        foot --check-config -c "$scratch/config/foot/foot.ini"
    fi
    rsync -a --backup --backup-dir="$backup/config" "$scratch/config/" "$config/"
    rsync -a --ignore-existing "$repo/wallpapers/" "$wallpapers/"
    if ! python3 "$repo/void/install-wallpapers.py" "$wallpapers"; then
        report_failure 'wallpaper download'
    fi
    if [[ ! -s "$state/wallpaper" && -r "$wallpapers/beach-blue.png" ]]; then
        printf '%s\n' "$wallpapers/beach-blue.png" > "$state/wallpaper"
    fi
    printf 'Config backups are in %s\n' "$backup"
}

install_fonts() {
    local font
    for font in IBMPlexMono JetBrainsMono NerdFontsSymbolsOnly; do
        curl -fsSL --retry 2 "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/$font.tar.xz" -o "$scratch/font.tar.xz" || return
        mkdir -p "$HOME/.local/share/fonts/$font" || return
        tar -xJf "$scratch/font.tar.xz" -C "$HOME/.local/share/fonts/$font" --wildcards '*.ttf' || return
        fc-cache "$HOME/.local/share/fonts/$font" || return
    done
}

if [[ ${1:-} == --fonts-only ]]; then
    install_fonts
    exit
fi

if [[ ${1:-} == --configs-only ]]; then
    install_configs
    (( ${#failures[@]} == 0 ))
    exit
fi

source /etc/os-release
if [[ $ID != void || $(xbps-uhelper arch) != x86_64 ]] || ! getconf GNU_LIBC_VERSION >/dev/null 2>&1; then
    printf 'Full installation requires x86_64 Void Linux with glibc.\n' >&2
    exit 1
fi

sudo xbps-install -S
sudo xbps-install -y bash curl ca-certificates git python3 rsync jq zstd xz     dbus elogind flatpak fontconfig foot neovim rofi fish-shell Waybar     gtk+3 libnotify libsecret nss alsa-lib pipewire wireplumber     xdg-user-dirs xdg-utils xdg-desktop-portal-gtk

# XBPS handles repository key enrollment interactively.
repository=https://universalrepo.pages.dev/void
printf 'Umbriel and Noctalia use %s, as documented upstream.\n' "$repository"
sudo xbps-install -S --repository="$repository"
sudo xbps-install --repository="$repository" -y umbriel noctalia

available=()
missing=()
while IFS= read -r package; do
    [[ -n "$package" && "$package" != \#* ]] || continue
    if xbps-query --repository="$repository" -R "$package" >/dev/null 2>&1; then
        available+=("$package")
    else
        missing+=("$package")
    fi
done < "$repo/void/packages.txt"
if (( ${#available[@]} )); then
    sudo xbps-install --repository="$repository" -y "${available[@]}"
fi
if (( ${#missing[@]} )); then
    printf 'CLI packages unavailable in enabled repositories: %s\n' "${missing[*]}" >&2
fi
if xbps-query --repository="$repository" -R awww >/dev/null 2>&1; then
    sudo xbps-install --repository="$repository" -y awww
else
    sudo xbps-install --repository="$repository" -y swww
fi

mkdir -p "$bin" "$apps" "$HOME/.local/opt"
export PATH="$bin:$PATH"
enable_service() {
    if [[ ! -e /var/service/$1 && ! -L /var/service/$1 ]]; then
        sudo ln -s "/etc/sv/$1" /var/service/
    fi
}
enable_service dbus
mkdir -p "$config/pipewire/pipewire.conf.d"
for dropin in wireplumber/10-wireplumber.conf pipewire/20-pipewire-pulse.conf; do
    source_path="/usr/share/examples/$dropin"
    destination="$config/pipewire/pipewire.conf.d/${dropin##*/}"
    if [[ -f "$source_path" && ! -e "$destination" && ! -L "$destination" ]]; then
        ln -s "$source_path" "$destination"
    fi
done

install_helium() {
    local asset digest url
    curl -fsSL --retry 2 https://api.github.com/repos/imputnet/helium-linux/releases/latest -o "$scratch/helium.json" || return
    asset=$(jq -er '.assets[] | select(.name | endswith("-x86_64.AppImage")) | [.digest, .browser_download_url] | @tsv' "$scratch/helium.json") || return
    IFS=$'\t' read -r digest url <<< "$asset"
    [[ $digest =~ ^sha256:[a-f0-9]{64}$ && $url == https://github.com/imputnet/helium-linux/releases/download/* ]] || return 1
    curl -fsSL --retry 2 "$url" -o "$scratch/helium.AppImage" || return
    printf '%s  %s\n' "${digest#sha256:}" "$scratch/helium.AppImage" | sha256sum -c - || return
    install -m755 "$scratch/helium.AppImage" "$HOME/.local/opt/helium.AppImage" || return
    cat > "$bin/helium" <<'LAUNCHER' || return
#!/bin/sh
export FONTCONFIG_FILE="$HOME/.config/net.imput.helium/ui-font.conf"
exec "$HOME/.local/opt/helium.AppImage" --appimage-extract-and-run "$@"
LAUNCHER
    chmod 755 "$bin/helium" || return
    cat > "$apps/helium.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Helium
Exec="$bin/helium" %U
Icon=web-browser
Categories=Network;WebBrowser;
MimeType=text/html;x-scheme-handler/http;x-scheme-handler/https;
DESKTOP
}

install_sota() {
    local asset="$scratch/sota-connect.pkg.tar.zst"
    curl -fsSL --retry 2 https://github.com/sotavpn/sotavpn-app/releases/download/v1.9.8/sota-connect-linux-x64.pkg.tar.zst -o "$asset" || return
    printf '%s  %s\n' e1eacc0f60eb57b541b8b189d08a82fbad75abdb3ac810b6f08bb63610542258 "$asset" | sha256sum -c - || return
    mkdir -p "$scratch/sota" || return
    tar --zstd -xf "$asset" -C "$scratch/sota" || return
    [[ -x "$scratch/sota/usr/lib/sota-connect/sotavpn" &&
       -x "$scratch/sota/usr/libexec/sota-connect/kittend" ]] || return 1
    sudo install -d /usr/local/lib/sota-connect /etc/sv/sota-connect || return
    sudo cp -a --no-preserve=ownership "$scratch/sota/usr/lib/sota-connect/." /usr/local/lib/sota-connect/ || return
    sudo install -m755 "$scratch/sota/usr/libexec/sota-connect/kittend" /usr/local/lib/sota-connect/kittend || return
    if ! getent group sota-connect >/dev/null; then
        sudo groupadd --system sota-connect || return
    fi
    sudo usermod -aG sota-connect "$(id -un)" || return
    sudo install -m755 "$repo/void/sota-run" /etc/sv/sota-connect/run || return
    enable_service sota-connect || return
    ln -sfn /usr/local/lib/sota-connect/sotavpn "$bin/sotavpn" || return
    cat > "$apps/org.interhive.sota.connect.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Sota Connect
Exec="$bin/sotavpn" %u
Categories=Network;
MimeType=x-scheme-handler/sota;x-scheme-handler/sota-connect;
DESKTOP
}



install_configs
install_fonts || report_failure 'Nerd Fonts'
install_helium || report_failure Helium
install_sota || report_failure 'Sota Connect'
if ! curl -fsSL --retry 2 https://releases.herdr.dev/app/install.sh -o "$scratch/install-herdr.sh" ||
   ! sh "$scratch/install-herdr.sh"; then
    report_failure Herdr
fi
if flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo; then
    while IFS= read -r app; do
        flatpak install --user --noninteractive -y flathub "$app" || report_failure "$app"
    done < "$repo/void/flatpaks.txt"
else
    report_failure Flathub
fi
printf '\nLog out and back in for the Sota Connect group, then select Umbriel at login if offered. From a TTY, run dbus-run-session umbriel.\n'
if (( ${#failures[@]} )); then
    printf 'Incomplete steps: %s\n' "${failures[*]}" >&2
    exit 1
fi
