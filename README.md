# Umbriel dotfiles

The same Umbriel desktop on NixOS and Arch Linux, with Waybar, Noctalia, the Foot terminal theme, Fish prompt, Helium, Rofi, LazyVim, and the custom Caps Lock layout. The bundled Matrix wallpapers include a static image and an animated GIF.

## NixOS

Use this repo as a module in your existing system flake. With the checkout at `~/Projects/umbriel-dotfiles`, add this input to `/etc/nixos/flake.nix`, replacing `YOUR_USER` with your username:

```nix
inputs.umbriel-dotfiles.url = "path:/home/YOUR_USER/Projects/umbriel-dotfiles";
```

Add `umbriel-dotfiles` to the arguments of `outputs`, then add this to your host’s `modules` list:

```nix
umbriel-dotfiles.nixosModules.default
```

If you previously imported the upstream Umbriel module directly, replace that module list entry with the one above. This module imports Umbriel and Noctalia and installs the desktop packages and font through NixOS. Helium comes from the [Helium browser community flake](https://github.com/oxcl/nix-flake-helium-browser).

Rebuild with your existing configuration name. The example uses `my-pc`:

```sh
sudo env NIX_CONFIG='extra-experimental-features = nix-command flakes' \
  nixos-rebuild switch --flake /etc/nixos#my-pc
cd ~/Projects/umbriel-dotfiles
./install-configs.sh
```

Run the config installer as your regular user after the rebuild. Select **Umbriel** from your display manager, or run `start-umbriel` from a text login.

## Arch Linux

Run this as your regular user:

```sh
./install-arch.sh
```

The installer uses pacman and Yay for the packages. Use `./install-arch.sh --list` to see the exact lists, or `./install-arch.sh --configs-only` if the packages are already installed. On a fresh machine, if you want to use the installed SDDM login screen, enable it with `sudo systemctl enable sddm.service`.

On both systems, the config installer backs up replaced files under `~/.backups/`. It installs the bundled Helium appearance preferences only if there is no existing Preferences file. Wallpapers are copied into `~/Pictures/wallpapers`.

## Shortcuts

| Shortcut | Action |
| --- | --- |
| Super+T or Super+Enter | Open Foot with Fish |
| Super+B or Super+Shift+Enter | Open Helium |
| Super+D or Super+Space | Open Rofi |
| Super+Alt+Space | Open Noctalia launcher |
| Super+Ctrl+W or Super+Ctrl+Space | Pick a wallpaper |
| Super+N | Toggle night light |
| Super+V | Toggle floating |
| Super+W | Close the focused window |
| Super+L | Cycle Scrolling, Dwindle, and Master |
| Super+Shift+/ | Show the full shortcut list |
| Super+Shift+E | Log out |

## Credits

The Umbriel config is based on the [Umbriel package example](https://github.com/noctalia-dev/umbriel). The Waybar and Rofi styles are adapted from [ViegPhunt’s dotfiles](https://github.com/ViegPhunt/Dotfiles). Upstream license notices are in `licenses/`.

## Install on Void Linux

For **x86_64 Void Linux with glibc**, run the installer as your regular account
from Void. It asks for sudo when installing system packages and services.

```bash
sudo xbps-install -S git
git clone https://github.com/Antiquay/umbriel-dotfiles.git
cd umbriel-dotfiles
./install-void.sh
```

The installer sets up Umbriel, Noctalia, Waybar, Rofi, Foot, Neovim, Fish,
the CLI tools in [the package list](void/packages.txt), and the applications
in [the Flatpak list](void/flatpaks.txt), including Vesktop and Telegram. It
installs Herdr from its upstream installer, downloads the official Helium
AppImage, and runs Sota Connect's daemon under runit. XBPS may prompt for the
signing key of [the Umbriel and Noctalia repository](https://docs.noctalia.dev/umbriel/installation/#void-linux).

Desktop settings are installed under `~/.config`, with copies of changed files
in `~/.backups/umbriel-void.*`. Wallpapers from
[Antiquay/wallpapers](https://github.com/Antiquay/wallpapers) go to
`~/Pictures/wallpapers` alongside the images bundled here, including the default
`beach-blue.png`. Existing wallpapers are kept. Account profiles,
logins, and VPN credentials stay local.

Log out and back in to pick up the Sota Connect group, then select **Umbriel**
at login. If your login manager does not offer a Wayland session, log in on a
TTY and run `dbus-run-session umbriel`.

Rerun the script to retry downloads or refresh the setup. Use
`./install-void.sh --configs-only` to refresh settings and wallpapers without
installing apps. This mode needs Bash, curl, rsync, and Python 3.

If icons show as dots or boxes on Void, update the checkout and run
`./install-void.sh --fonts-only` to install the Nerd Fonts and symbol fallback.
Close and reopen the affected apps so they pick up the fonts.
