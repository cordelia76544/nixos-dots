{...}:{
  system.stateVersion = "26.11";
  users.users.davyjones.extraGroups = ["networkmanager" "wheel" "kvm" "audio"];
  imports = [
    ../common/system.nix
    ../../svc/wsl.nix
  ];
  wsl.enable = true;
  wsl.defaultUser = "davyjones";
  networking.hostName = "wsl";
}