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
    ../../hardwares
    ../../apps/virt
    #./apps/tools/singbox.nix
    ../../apps/games/steam.nix
    ../../apps/medias/musics
    ../../modules/wm/wm.nix
    ../../modules/wm/hyprland.nix
    ../../wm/dm.nix
    ../../wm/dwm/dwm.nix
    ../../apps/tools/system
    ../../svc
    ../common/system.nix
  ];

  # Use the systemd-boot EFI boot loader.
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
      systemd-boot.configurationLimit = 10;
    };
    kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-bore-lto-x86_64-v3;
    zfs.package = config.boot.kernelPackages.zfs_cachyos;
    #kernelPackages = pkgs.linuxPackages;
    #zfs.package = pkgs.zfs;
    kernelModules = [
      "tcp_bbr"
      "nfnetlink_queue"
      "ntsync"
    ];
    #kernelParams = [
    #  "mem_sleep_default=s2idle"
    #  ''acpi_osi="!Windows 2020"''
    #];
    kernel.sysctl = {
      "net.core.default_qdisc" = "fq";
      "net.ipv4.tcp_congestion_control" = "bbr";
    };
    supportedFilesystems = ["zfs"];
    extraModprobeConfig = ''
      options zfs zfs_arc_max=8589934592
      options zfs zfs_arc_min=1073741824
    '';
    zfs.forceImportRoot = false;
    initrd.systemd = {
      services.zfs-rollback = {
        description = "Rollback ZFS root to blank snapshot";

        wantedBy = ["initrd.target"];
        requires = ["zfs-import-rpool.service"];
        after = ["zfs-import-rpool.service"];
        before = ["sysroot.mount"];

        unitConfig.DefaultDependencies = false;

        path = [config.boot.zfs.package];

        serviceConfig.Type = "oneshot";

        script = ''
          zfs rollback -r rpool/root@blank
        '';
      };
    };
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };
  nix.optimise.automatic = true;
  local.wm = "hyprland";

  networking = {
    hostName = "nixos";
    hostId = "78f5e633";
    networkmanager.enable = true;
  };

  nix.settings.substituters = [
    #"https://cache.garnix.io"
    "https://cache.lantian.pub/lantian"
    #"https://prismlauncher.cachix.org"
    #"https://cordelia-nix.cachix.org"
  ];
  nix.settings.trusted-public-keys = [
    #"cache.garnix.io:CTFPyKSLcx5RMJKfLo5EEPUObbA78b0YQ2DTCJXqr9g="
    "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
    #"prismlauncher.cachix.org-1:9/n/FGyABA2jLUVfY+DEp4hKds/rwO+SCOtbOkDzd+c="
    #"cordelia-nix.cachix.org-1:wzCGlaWVFKpKH4JPVbkj7658BVJZgtjA9KrTd8a2cM0="
  ];

  nixpkgs.overlays = [
    inputs.nix-cachyos-kernel.overlays.pinned
    (final: prev: {
      hyprglass = final.callPackage ../../wm/hyprland/pkgs/hyprglass.nix {};
    })
  ];

  # Configure network proxy if necessary
  #networking.proxy.default = "http://172.20.10.5:7897/";
  #networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain,192.168.0.0/16,172.16.0.0/12,10.0.0.0/8";


  users.users.davyjones.extraGroups = ["networkmanager" "wheel" "libvirtd" "kvm" "gamemode" "audio" "asus-users" "incus-admin"];

  environment.persistence."/persist" = {
    hideMounts = true;
    allowTrash = true;
    directories = [
      "/var/lib/nixos"
      "/var/lib/systemd"
      "/etc/NetworkManager/system-connections"
      "/var/lib/NetworkManager"
      "/var/lib/bluetooth"
      "/var/lib/ly"
      "/var/lib/AccountsService"
      "/var/lib/polkit-1"
      "/etc/asusd"
      "/etc/dae/persist.d"
      "/etc/ssh"
      "/var/lib/incus"
      "/var/lib/sing-box-daemon-reF1nd"
      {
        directory = "/var/lib/honk";
        user = "root";
        group = "root";
        mode = "0700";
      }
    ];
    files = [
      "/etc/machine-id"
      "/etc/ly/save.txt"
      #"/etc/cardwire.toml"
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
    gamemode
    xarchiver
  ];

  programs = {
    niri = {
      enable = false;
      package = pkgs.niri;
    };
    gamemode = {
      enable = true;
    };

    localsend = {
      enable = true;
      openFirewall = true;
    };
    sfl-ref1nd.enable = true;
    # gnupg.agent.enable = true;
  };

  security.pam.services = {
    slock = {};
    greetd.u2fAuth = true;
    login = {
      u2fAuth = true;
      enableGnomeKeyring = true;
    };
    swaylock.u2fAuth = true;
    hyprlock = {};
  };

  systemd.tmpfiles.rules = [
    "L+ /home/davyjones/nixos - - - - /persist/home/davyjones/nixos"
  ];

  environment.etc."lvm/lvm.conf".text = ''
    config {}

    devices {
      global_filter = [
        "r|/dev/zd.*|",
        "r|/dev/zvol/.*|",
        "a|.*|"
      ]
    }
  '';

  zramSwap = {
    enable = true;
    memoryPercent = 25;
    algorithm = "zstd";
  };
  documentation.nixos.enable = false;
  system.stateVersion = "26.05";
}
