{pkgs, ...}: let
  kata = pkgs.kata-runtime;
  # The jailer starts Firecracker in a chroot without the host's Nix store.
  firecracker = pkgs.pkgsStatic.firecracker;
  pool = "kata_vg-devpool-tpool";
in {
  environment.systemPackages = with pkgs; [nerdctl kata firecracker lvm2];

  # Use the Firecracker defaults and guest assets from the same Kata release.
  environment.etc."kata-containers/configuration.toml".source =
    pkgs.runCommand "kata-firecracker.toml" {
      nativeBuildInputs = [pkgs.gnumake pkgs.yq-go];
    } ''
      cp -r --no-preserve=mode ${kata.src} source
      cd source/src/runtime
      export GOPATH="$TMPDIR/gopath"
      mkdir -p "$GOPATH/bin"
      ln -s ${pkgs.yq-go}/bin/yq "$GOPATH/bin/yq"
      make config/configuration-fc.toml ARCH=amd64 DEFAULT_HYPERVISOR=firecracker \
        PREFIXDEPS=${kata.kata-images} FCBINDIR=${firecracker}/bin
      cp config/configuration-fc.toml "$out"
    '';

  virtualisation.containerd = {
    enable = true;
    settings = {
      required_plugins = ["io.containerd.snapshotter.v1.devmapper"];
      plugins."io.containerd.snapshotter.v1.devmapper" = {
        pool_name = pool;
        root_path = "/var/lib/containerd/devmapper";
        base_image_size = "10GB";
      };
      plugins."io.containerd.grpc.v1.cri".containerd = {
        snapshotter = "devmapper";
        runtimes.kata.runtime_type = "io.containerd.kata.v2";
      };
    };
  };

  systemd.services.containerd = {
    path = with pkgs; [kata lvm2 e2fsprogs util-linux iproute2];
    preStart = ''
      lvm lvchange -ay kata_vg/devpool
      dmsetup status ${pool}
    '';
  };

  environment.etc."nerdctl/nerdctl.toml".text = ''
    snapshotter = "devmapper"
    cni_path = "${pkgs.cni-plugins}/bin"
  '';
  boot.kernel.sysctl."net.ipv4.ip_forward" = 1;
}
