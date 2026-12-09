{
  pkgs,
  lib,
  osConfig,
  config,
  ...
}: {
  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    size = 32;
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
  };
  xdg.portal.enable = lib.mkForce false;

  imports = [
    ../../wm/hyprland
    ../../wm/dwm
    ../../apps/games
    ../../apps/term
    ../../apps/browsers
    ../../apps/medias/videos
    ../../apps/mimeapp.nix
    ../../apps/rofi
    ../../apps/tools/hm
    ../common/home.nix
  ];

  home.persistence."/persist" = {
    allowTrash = true;
    directories = [
      # user dir
      "Desktop"
      "Documents"
      "Downloads"
      "Pictures"
      "Videos"
      "Music"
      "Workspace"
      "backup"
      "ChatGPT"

      # ssh, gnupg, k8s...
      ".ssh"
      ".pki"
      {
        directory = ".gnupg/openpgp-revocs.d";
        mode = "0700";
      }
      {
        directory = ".gnupg/private-keys-v1.d";
        mode = "0700";
      }
      ".config/sops/age"
      ".kube"

      ".config/helm"
      ".local/share/helm"
      ".cache/helm"
      ".local/share/keyrings"
      ".config/dconf"
      ".local/state/wireplumber"
      #".local/share/nvim"

      # browser
      ".config/BraveSoftware"

      # input methods
      #".config/fcitx5"
      ".local/share/fcitx5"
      #".config/copyq"
      #".local/share/copyq"

      # games
      ".local/share/PrismLauncher"
      ".config/PrismLauncher"
      ".steam"

      # editors
      #".vscode"
      #".config/Code"
      ".local/state/nvim"
      ".config/zed"
      ".local/share/zed"

      # shell
      ".local/share/direnv"
      ".local/share/zoxide"
      ".local/share/zsh"

      # Remmina
      ".local/share/remmina"
      ".config/remmina"

      ".config/obsidian"
      ".config/Termius"
      ".config/networkmanager-dmenu"
      #".local/share/Trash"
      ".local/share/org.localsend.localsend_app"
      ".local/share/TelegramDesktop"

      # wechat
      #".xwechat"
      #"xwechat_files"

      # wps
      ".config/Kingsoft"
      ".local/share/Kingsoft"

      # flatpak
      ".local/share/flatpak"
      ".var/app"

      # ai
      ".config/Codex"
      ".codex"

      # zotero
      ".zotero"
      ".mozilla"

      # cache
      ".cache/restic"
      ".cache/nix"
      ".cache/mesa_shader_cache"
      ".cache/protonfixes"

      # filesManager
      ".config/Thunar"

      ".kodi"
      ".config/matugen/target"
      ".config/qt6ct"
      ".cache/nvidia"
      ".cache/qtshadercache-x86_64-little_endian-lp64"
      ".config/incus"
      ".config/sing-box-reF1nd"
      ".config/rog"
    ];
    files = [
      ".fehbg"
      "ly-session.log"
      ".cache/rofi-entry-history.txt"
      ".cache/rofi3.druncache"
    ];
  };

  home.packages = with pkgs; [
    kdePackages.qt6ct
    # utils
    (qimgv.override {
      mpv = pkgs.mpv.override {youtubeSupport = false;};
    })

    # misc
    pavucontrol
    brightnessctl

    # system tools
    remmina
    wpsoffice-cn
    zathura
    imagemagick
    telegram-desktop
    android-tools
  ];

  xresources.properties = let
    dpi =
      if osConfig.local.wm == "dwm"
      then 144
      else 154;
  in {
    "Xft.dpi" = dpi;
    "Xft.antialias" = 1;
    "Xft.hinting" = 1;
    "Xft.hintstyle" = "hintslight";
    "Xft.rgba" = "rgb";
  };

  xdg.dataFile."fonts/windows".source =
    config.lib.file.mkOutOfStoreSymlink
    "${config.home.homeDirectory}/Documents/msfonts";
  home.stateVersion = "26.05";
}
