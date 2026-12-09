{
  pkgs,
  inputs,
  ...
}: let
  unstable = import inputs.nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
    config = pkgs.config;
  };
in {
  home.packages = [
    unstable.chatgpt
    #(unstable.chatgpt.override {
    #  tectonic-unwrapped = tectonic-fixed;
    #  codex = null;
    #})
  ];
}
