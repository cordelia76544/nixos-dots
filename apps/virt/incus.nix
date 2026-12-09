{
  lib,
  pkgs,
  ...
}: {
  virtualisation.incus = {
    enable = true;
    ui.enable = true;
    socketActivation = true;
  };
  networking.firewall.trustedInterfaces = ["incusbr0"];
  systemd.services = {
    incus-startup.serviceConfig = {
      TimeoutStopSec = lib.mkForce "30s";
    };
    incus.path = [pkgs.virtiofsd];
  };
  environment.systemPackages = [pkgs.virtiofsd];
}
