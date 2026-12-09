{
  lib,
  stdenv,
  fetchFromGitHub,
  hyprland,
  pkg-config,
  wayland-scanner,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "hyprglass";
  version = "1.2.0";

  src = fetchFromGitHub {
    owner = "hyprnux";
    repo = "hyprglass";
    rev = "v1.2.0";
    hash = "sha256-yWfeuLNVhoLYDmrFrZ8YDoHSFObwvKoplwHvTulPWTs=";
  };

  nativeBuildInputs = [
    pkg-config
    wayland-scanner
  ];

  buildInputs = [hyprland] ++ hyprland.buildInputs;

  # 上游 Makefile 只产出 hyprglass.so，没有 install target
  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib
    cp hyprglass.so $out/lib/libhyprglass.so
    runHook postInstall
  '';

  meta = {
    description = "Liquid Glass inspired plugin for Hyprland";
    homepage = "https://github.com/hyprnux/hyprglass";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
  };
})
