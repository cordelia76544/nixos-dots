{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
    #daeuniverse.url = "github:daeuniverse/flake.nix";
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
    impermanence.url = "github:nix-community/impermanence";
    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.11";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sfl-ref1nd = {
      url = "github:cordelia76544/sfl-ref1nd-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    clash-rules = {
      url = "github:Loyalsoldier/clash-rules/release";
      flake = false;
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vscode-server = {
      url = "github:nix-community/nixos-vscode-server";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    impermanence,
    determinate,
    nixvim,
    nix-cachyos-kernel,
    sops-nix,
    ...
  } @ inputs: {
    nixosConfigurations = {
      nixos = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs;
        };

        modules = [
          {nixpkgs.hostPlatform = "x86_64-linux";}
          determinate.nixosModules.default
          ./host/nixos/configuration.nix
          impermanence.nixosModules.impermanence
          #inputs.daeuniverse.nixosModules.dae
          #inputs.daeuniverse.nixosModules.daed
          inputs.sfl-ref1nd.nixosModules.default
          inputs.sfl-ref1nd.nixosModules.honk
          sops-nix.nixosModules.sops
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              users.davyjones = ./host/nixos/home.nix;
              extraSpecialArgs = {inherit inputs;};
            };
          }
        ];
      };
      wsl = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs;
        };

        modules = [
          {nixpkgs.hostPlatform = "x86_64-linux";}
          determinate.nixosModules.default
          ./host/wsl/configuration.nix
          inputs.sfl-ref1nd.nixosModules.default
          inputs.sfl-ref1nd.nixosModules.honk
          sops-nix.nixosModules.sops
          home-manager.nixosModules.home-manager
          inputs.nixos-wsl.nixosModules.default
          inputs.vscode-server.nixosModules.default
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              users.davyjones = ./host/wsl/home.nix;
              extraSpecialArgs = {inherit inputs;};
            };
          }
        ];
      };
    };
  };
}
