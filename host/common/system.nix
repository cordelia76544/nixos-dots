# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{
  lib,
  pkgs,
  config,
  inputs,
  ...
}: {
  imports = [
    ../../secrets
  ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };
  nix.optimise.automatic = true;

  networking.nftables.enable = true;

  time.timeZone = "Asia/Shanghai";

  # Configure network proxy if necessary
  #networking.proxy.default = "http://172.20.10.5:7897/";
  #networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain,192.168.0.0/16,172.16.0.0/12,10.0.0.0/8";
  i18n = {
    defaultLocale = "zh_CN.UTF-8";
    supportedLocales = [
      "zh_CN.UTF-8/UTF-8"
      "en_US.UTF-8/UTF-8"
      "C.UTF-8/UTF-8"
    ];
  };

  nixpkgs.config.allowUnfree = true;
  environment.pathsToLink = ["/share/applications" "/share/xdg-desktop-portal" "/share/glib-2.0/schemas"];

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-hyprland
      pkgs.xdg-desktop-portal-gtk
    ];
    config = {
      hyprland = {
        default = ["hyprland" "gtk"];
        "org.freedesktop.impl.portal.FileChooser" = ["gtk"];
      };
    };
  };

  users.users.davyjones = {
    isNormalUser = true;
    description = "Davy Jones";
    shell = pkgs.zsh;
    hashedPasswordFile = config.sops.secrets.davyjones-password.path;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINc6JEWFEza8HxJzyFGSGewNI6ej+c32FeA2AKlOVEOy cordeliahoward@outlook.com"
    ];
  };

  fonts = {
    fontDir.enable = true;
    enableDefaultPackages = true;
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      nerd-fonts.symbols-only
      nerd-fonts.jetbrains-mono
      nerd-fonts.fira-code
      corefonts
      liberation_ttf
      dejavu_fonts
    ];

    fontconfig = {
      defaultFonts = {
        serif = ["Noto Serif CJK SC" "Symbols Nerd Font" "Noto Serif"];
        sansSerif = ["Noto Sans CJK SC" "Symbols Nerd Font" "Noto Sans"];
        monospace = ["Noto Sans Mono CJK SC" "Symbols Nerd Font Mono" "Google Sans Code" "Noto Sans Mono"];
      };
      cache32Bit = true;
    };
  };

  environment.systemPackages = with pkgs; [
    wget
    git
    adwaita-icon-theme
    polkit_gnome
    glib
    gsettings-desktop-schemas
    gtk3
    xauth
    freetype
    ssh-to-age
    sops
    age
  ];

  programs = {
    zsh.enable = true;
    dconf.enable = true;
  };

  security.polkit.enable = true;
  security.pam.services = {
    polkit-1.u2f.control = "sufficient";
    sudo = {
      u2fAuth = true;
      rules.auth.u2f.control = lib.mkForce "sufficient";
    };
  };

  environment.sessionVariables = {
    XDG_DATA_DIRS = [
      "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
      "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}"
      "$XDG_DATA_DIRS"
      #"/var/lib/flatpak/exports/share"
      #"$HOME/.local/share/flatpak/exports/share"
    ];
  };

  nix.settings.experimental-features = ["nix-command" "flakes"];
}
