{ inputs, pkgs, lib, config, ... }:
let
  blockAds = true;
  convert = name: pkgs.runCommand "smartdns-${name}.txt" {} ''
    LC_ALL=C ${pkgs.gawk}/bin/awk -f ${./convert-clash.awk} \
      ${inputs.clash-rules}/${name}.txt > "$out"
  '';

  # SmartDNS 需要在读取 address 规则之前看到对应的 domain-set。
  adRules = pkgs.writeText "smartdns-ads.conf" ''
    domain-set -name ads -type list -file ${convert "reject"}
    address /domain-set:ads/#
  '';
in {
  imports = [ ./smartdns.nix ];
  config = lib.mkIf config.services.smartdns.enable {
    services.smartdns.settings = {
      domain-set = "-name cn_domains -type list -file ${convert "direct"}";
      nameserver = [ "/cn/cn" "/domain-set:cn_domains/cn" ];
    } // lib.optionalAttrs blockAds {
      conf-file = "${adRules}";
    };
  };
}
