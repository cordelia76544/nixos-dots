{lib,...}:{
  imports = [
    ./honk.nix
  ];
  services = {
    tailscale = {
      enable = true;
      useRoutingFeatures = "client";
      openFirewall = true;
      extraUpFlags = ["--ssh"];
      extraSetFlags = ["--ssh"];
    };
    openssh = {
      enable = true;
      openFirewall = true;
      ports = [18964];
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
      };
    };
    pcscd.enable = true;
    fstrim.enable = lib.mkDefault true;
    gnome.gnome-keyring.enable = true;
    resolved.enable = false;
    lvm.enable = true;
    vscode-server.enable = true;
  };
  networking.firewall.trustedInterfaces = ["tailscale0"];
}
