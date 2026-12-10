{
  description = "Umbriel desktop and dotfiles for NixOS and Arch Linux";

  inputs = {
    umbriel.url = "github:noctalia-dev/umbriel/cachix";
    noctalia.url = "github:noctalia-dev/noctalia";
    helium.url = "github:oxcl/nix-flake-helium-browser";
  };

  outputs = { umbriel, noctalia, helium, ... }: {
    nixosModules.default = { lib, pkgs, ... }: {
      imports = [
        umbriel.nixosModules.default
        noctalia.nixosModules.default
      ];

      programs.umbriel.enable = true;
      programs.noctalia.enable = true;
      programs.fish.enable = true;

      nix.settings = {
        extra-substituters = [ "https://noctalia.cachix.org" ];
        extra-trusted-public-keys = [
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        ];
      };

      fonts.packages = [ pkgs.nerd-fonts.blex-mono ];

      environment.systemPackages = with pkgs; [
        helium.packages.${pkgs.stdenv.hostPlatform.system}.helium
        awww bat btop brightnessctl cmatrix curl eza fastfetch fd
        fontconfig foot fzf ghostty git kitty lazygit libnotify
        neovim pavucontrol playerctl python3 ripgrep rofi waybar
        wl-clipboard xdg-utils zoxide
        kdePackages.dolphin
      ];

      xdg.portal.extraPortals = lib.mkAfter [ pkgs.xdg-desktop-portal-gtk ];
    };
  };
}
