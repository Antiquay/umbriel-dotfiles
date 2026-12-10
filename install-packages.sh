#!/usr/bin/env bash
set -euo pipefail

official=(
    base-devel git curl libarchive fontconfig python xdg-utils
    noctalia waybar foot fish rofi awww sddm
    ghostty kitty fastfetch cmatrix btop neovim dolphin
    eza bat fzf zoxide lazygit ripgrep fd
    playerctl brightnessctl pavucontrol blueman wl-clipboard libnotify
    xdg-desktop-portal-gtk
)
aur=(umbriel-git xdg-desktop-portal-umbriel-git helium-browser-bin)
if [[ ${1:-} == --list ]]; then
    printf 'Arch packages: %s\n' "${official[*]}"
    printf 'AUR packages: %s\n' "${aur[*]}"
    exit
fi
if (( EUID == 0 )); then
    printf 'Run as your regular user. The installer will prompt for sudo when needed.\n' >&2
    exit 1
fi

if ! command -v pacman >/dev/null; then
    printf 'This package installer requires Arch Linux and pacman.\n' >&2
    exit 1
fi

sudo pacman -Syu --needed "${official[@]}"
if ! command -v yay >/dev/null; then
    build=$(mktemp -d)
    trap 'rm -rf -- "$build"' EXIT
    git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$build/yay-bin"
    (cd "$build/yay-bin" && makepkg -si)
fi
yay -S --needed "${aur[@]}"
