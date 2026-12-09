{
  pkgs,
  lib,
  osConfig,
  config,
  ...
}: {
  home.username = "davyjones";
  home.homeDirectory = "/home/davyjones";

  imports = [
    ../../apps/shell/zsh.nix
  ];

  home.sessionVariables = {
    LANG = "zh_CN.UTF-8";
  };

  home.packages = with pkgs; [
    fastfetch
    papirus-icon-theme
    zip
    xz
    unzip
    p7zip
    unrar
    ripgrep # recursively searches directories for a regex pattern
    jq # A lightweight and flexible command-line JSON processor
    yq-go # yaml processor https://github.com/mikefarah/yq
    eza # A modern replacement for ‘ls’
    fzf # A command-line fuzzy finder
    aria2 # A lightweight multi-protocol & multi-source command-line download utility
    lua
    openssl
    python3
    nodejs

    # misc
    file
    which
    tree
    gnused
    gnutar
    gawk
    zstd
    gnupg
    htop
    autocutsel

    # system call monitoring
    strace # system call monitoring
    ltrace # library call monitoring
    lsof # list open files
    libnotify
    kubectl

    # system tools
    sysstat
    lm_sensors # for `sensors` command
    ethtool
    pciutils # lspci
    usbutils # lsusb
    googlesans-code
  ];

  programs.zoxide = {
    enable = true;
    options = [
      "--cmd cd"
    ];
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  dconf.settings = {
    "org/gtk/settings/file-chooser" = {
      window-size = lib.hm.gvariant.mkTuple [800 600];
    };
    "org/gtk/gtk4/settings/file-chooser" = {
      window-size = lib.hm.gvariant.mkTuple [800 600];
    };
  };

  fonts.fontconfig.enable = true;
}
