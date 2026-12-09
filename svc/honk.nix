{...}: {
  services.honk-proxy = {
    enable = true;
    startAtBoot = false;
    tray.enable = true;
  };

  networking.firewall = {
    checkReversePath = "loose";
    trustedInterfaces = ["dae0"]; # 与已有接口列表合并
    logReversePathDrops = true;
  };
}
