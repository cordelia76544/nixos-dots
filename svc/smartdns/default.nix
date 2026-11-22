{
  inputs,
  pkgs,
  lib,
  config,
  ...
}: let
  blockAds = true;
  convert = name:
    pkgs.runCommand "smartdns-${name}.txt" {} ''
      LC_ALL=C ${pkgs.gawk}/bin/awk -f ${./convert-clash.awk} \
        ${inputs.clash-rules}/${name}.txt > "$out"
    '';
in {
  config = lib.mkIf config.services.smartdns.enable {
    services.smartdns.settings =
      {
        domain-set =
          [
            "-name cn_domains -type list -file ${convert "direct"}"
          ]
          ++ lib.optional blockAds "-name ads -type list -file ${convert "reject"}";
        nameserver = ["/cn/cn" "/domain-set:cn_domains/cn"];
      }
      // lib.optionalAttrs blockAds {
        address = "/domain-set:ads/#";
      };
  };
  imports = [./smartdns.nix];
}
