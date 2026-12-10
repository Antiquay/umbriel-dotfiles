#!/usr/bin/env bash
config="${XDG_CONFIG_HOME:-$HOME/.config}"
umbriel subscribe windows,workspaces | while IFS= read -r event; do
    if grep -Fqx '/* window */' "$config/umbriel/background.css"; then
        "$config/umbriel/waybar-background.py" --refresh
    fi
done
