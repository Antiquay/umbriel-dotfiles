#!/usr/bin/env python3
"""Cycle the bar background and follow the current workspace in terminal mode."""
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
umbriel = bool(os.environ.get("UMBRIEL_SOCKET"))
style = config / ("umbriel/background.css" if umbriel else "waybar/background.css")


def setting(path, key, separator=r"\s*=\s*"):
    if not path.is_file():
        return None
    pattern = rf"^\s*{re.escape(key)}{separator}(.*?)\s*$"
    matches = re.findall(pattern, path.read_text(), re.M)
    return matches[-1] if matches else None


def hex_color(value):
    if value and re.fullmatch(r"#?[0-9a-fA-F]{6}", value):
        return "#" + value.lstrip("#")
    return None


def terminal_color(kind):
    if kind == "foot":
        return hex_color(setting(config / "foot/foot.ini", "background"))
    if kind == "kitty":
        return hex_color(setting(config / "kitty/kitty.conf", "background", r"\s+")) or "#000000"
    if kind == "ghostty":
        settings = config / "ghostty/config"
        color = hex_color(setting(settings, "background"))
        if color:
            return color
        theme = setting(settings, "theme")
        if theme:
            for folder in (config / "ghostty/themes", Path("/usr/share/ghostty/themes")):
                color = hex_color(setting(folder / theme, "background"))
                if color:
                    return color
        default = subprocess.check_output(["ghostty", "+show-config", "--default"], text=True)
        return hex_color(next((line.partition("=")[2].strip() for line in default.splitlines()
                               if line.startswith("background =")), None))
    return None


def workspace_background():
    classes = {"foot": "foot", "footclient": "foot", "kitty": "kitty",
               "com.mitchellh.ghostty": "ghostty", "ghostty": "ghostty",
               "local.desktop.ghosttyblackarch": "ghostty"}
    if umbriel:
        windows = subprocess.check_output(["umbriel", "windows"], text=True).splitlines()
        for line in sorted(windows, key=lambda row: not row.startswith("*")):
            app_id = line.lstrip("* ").split("\t", 1)[0].lower()
            if app_id in classes:
                return terminal_color(classes[app_id]) or "@background"
        return "@background"
    workspace = json.loads(subprocess.check_output(["hyprctl", "-j", "activeworkspace"]))
    clients = json.loads(subprocess.check_output(["hyprctl", "-j", "clients"]))
    terminals = [window for window in clients if window["workspace"]["id"] == workspace["id"]
                 and window["class"].lower() in classes and not window.get("hidden", False)]
    if not terminals:
        return "@background"
    terminal = min(terminals, key=lambda window: (window["focusHistoryID"] < 0, window["focusHistoryID"]))
    return terminal_color(classes[terminal["class"].lower()]) or "@background"


def main():
    current = style.read_text()
    mode = current.splitlines()[0].removeprefix("/* ").removesuffix(" */")
    if sys.argv[1:] == ["--refresh"]:
        if mode != "window":
            return
    else:
        mode = {"translucent": "black", "black": "window"}.get(mode, "translucent")
    color = workspace_background() if mode == "window" else {
        "black": "#000000", "translucent": "alpha(@background, 0.92)" if umbriel else "alpha(@background, 0.6)",
    }[mode]
    updated = f"/* {mode} */\nwindow#waybar {{ background: {color}; }}\n"
    if updated != current:
        with tempfile.NamedTemporaryFile(mode="w", dir=style.parent, delete=False) as pending:
            pending.write(updated)
        Path(pending.name).replace(style)
        if umbriel:
            command = rf"^waybar -c {re.escape(str(config / 'umbriel/waybar.jsonc'))} "
            subprocess.run(["pkill", "-USR2", "-f", command], check=False)
        else:
            subprocess.run(["pkill", "-USR2", "-x", "waybar"], check=False)


if __name__ == "__main__":
    main()
