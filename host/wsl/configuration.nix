{lib,...}:{
  system.stateVersion = "26.11";
  users.users.davyjones.extraGroups = ["wheel" "kvm" "audio"];
  imports = [
    ../common/system.nix
    ../../apps/virt/wsl.nix
    ../../svc/wsl.nix
  ];
  wsl.enable = true;
  wsl.defaultUser = "davyjones";
  networking.hostName = "wsl";
  networking.firewall.checkReversePath = lib.mkForce false;
}
