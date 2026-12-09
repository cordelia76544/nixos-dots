{ pkgs, lib, ... }:

let
  # 与你当前 nixpkgs 中 kata-runtime 版本保持接近即可
  kataVersion = "3.29.0";
  kataArch = if pkgs.stdenv.hostPlatform.isAarch64 then "arm64" else "amd64";

  # 1. 使用 fetchurl 下载官方静态包
  kataStaticTarball = pkgs.fetchurl {
    url = "https://github.com/kata-containers/kata-containers/releases/download/${kataVersion}/kata-static-${kataVersion}-${kataArch}.tar.zst";
    # 首次构建时保留 fakeHash，nixos-rebuild 会报错并打印出真实的 sha256，替换回来即可
    hash = "sha256-GdAkFAW8K4/cdCQPOBqwIYgNHYx63x/XhZ+PY3DnNfM=";
  };

  # 2. 仅提取 Guest 内核与 Rootfs 镜像到 Nix Store
  kataAssets = pkgs.runCommand "kata-assets-${kataVersion}" {
    nativeBuildInputs = [ pkgs.zstd pkgs.gnutar ];
  } ''
    mkdir -p $out tmp
    tar --zstd -xf ${kataStaticTarball} -C tmp
    cp -a tmp/opt/kata/share/kata-containers/. $out/
  '';

  # 3. 包装 shim，指定 Firecracker 专用配置文件
  kataFcShim = pkgs.writeShellScriptBin "containerd-shim-kata-fc-v2" ''
    export KATA_CONF_FILE=/etc/kata-containers/configuration-fc.toml
    exec ${pkgs.kata-runtime}/bin/containerd-shim-kata-v2 "$@"
  '';
in
{
  boot.kernelModules = [
    "br_netfilter"
    "kvm-intel" # 如果是 AMD CPU，请改为 "kvm-amd"
    "vhost_vsock"
    "vhost_net"
    "dm_thin_pool"
  ];

  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1;
    "net.bridge.bridge-nf-call-iptables" = 1;
    "net.bridge.bridge-nf-call-ip6tables" = 1;
  };

  services.lvm.enable = true;

  environment.systemPackages = with pkgs; [
    kata-runtime
    firecracker
    nerdctl
    cni-plugins
    lvm2
    thin-provisioning-tools
  ];

  # 避免 sudo nerdctl 丢失 CNI_PATH
  environment.etc."nerdctl/nerdctl.toml".text = ''
    cni_path = "${pkgs.cni-plugins}/bin"
  '';

  # 4. 直接引用 Nix Store 中的内核与镜像路径
  environment.etc."kata-containers/configuration-fc.toml".text = ''
    [hypervisor.firecracker]
    path = "${pkgs.firecracker}/bin/firecracker"
    jailer_path = "${pkgs.firecracker}/bin/jailer"
    kernel = "${kataAssets}/vmlinux.container"
    image = "${kataAssets}/kata-containers.img"
    default_vcpus = 1
    default_memory = 2048

    [runtime]
    enable_cpu_memory_hotplug = false
  '';

  virtualisation.containerd = {
    enable = true;
    settings = {
      version = 2;
      plugins = {
        "io.containerd.snapshotter.v1.devmapper" = {
          pool_name = "kata_vg-devpool";
          root_path = "/var/lib/containerd/devmapper";
          base_image_size = "10GB";
          discard_blocks = true;
        };
        "io.containerd.grpc.v1.cri".containerd.runtimes.kata-fc = {
          runtime_type = "${kataFcShim}/bin/containerd-shim-kata-fc-v2";
          snapshotter = "devmapper";
        };
      };
    };
  };
}