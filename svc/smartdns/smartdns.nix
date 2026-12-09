{pkgs, ...}: {
  # 本机工作站通过 NetworkManager 联网，系统解析器只使用回环地址。
  networking.networkmanager.dns = "none";
  services.resolved.enable = false;
  networking.resolvconf.enable = false;
  environment.etc."resolv.conf".text = "nameserver 127.0.0.1\n";

  services.smartdns = {
    enable = true;
    settings = {
      bind = "127.0.0.1:53";
      bind-tcp = "127.0.0.1:53";
      server-https = [
        "https://cloudflare-dns.com/dns-query -host-ip 1.1.1.1 -tls-host-verify cloudflare-dns.com"
        "https://dns.google/dns-query -host-ip 8.8.8.8 -tls-host-verify dns.google"
        "https://313510-yjs5pfa4ui89k60b.alidns.com/dns-query -host-ip 223.5.5.5 -tls-host-verify dns.alidns.com -group cn -exclude-default-group"
        "https://doh.pub/dns-query -host-ip 1.12.12.12 -tls-host-verify doh.pub -group cn -exclude-default-group"
      ];
    };
  };
  systemd.services.smartdns.path = [pkgs.gzip];
}
