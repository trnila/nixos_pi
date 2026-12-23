{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/master";
  inputs.nixpkgs_stable.url = "github:NixOS/nixpkgs/nixos-26.11";
  inputs.nextbike.url = "github:trnila/nextbike_rides_viewer";
  inputs.assistant.url = "github:trnila/assistant";
  inputs.home-manager = {
    url = "github:nix-community/home-manager/release-26.11";
    inputs.nixpkgs.follows = "nixpkgs_stable";
  };
  inputs.pre-commit-hooks = {
    url = "github:cachix/pre-commit-hooks.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs_stable,
      home-manager,
      nextbike,
      assistant,
      pre-commit-hooks,
    }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
      overlays = [ (import ./pkgs) ];
      pkgsFor =
        system:
        import nixpkgs {
          inherit system overlays;
        };
      assistantTag = assistant.rev;
    in
    {
      pkgs = forAllSystems pkgsFor;

      nixosConfigurations.pi = nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        specialArgs = {
          inherit assistantTag;
        };
        modules = [
          ./hosts/pi
          nextbike.nixosModules.default

          {
            nixpkgs.hostPlatform = "aarch64-linux";
            nixpkgs.overlays = overlays;
          }

          (
            { modulesPath, ... }:
            {
              imports = [
                "${modulesPath}/installer/sd-card/sd-image-aarch64.nix"
                "${modulesPath}/profiles/minimal.nix"
              ];
              sdImage.compressImage = false;
            }
          )
        ];
      };

      nixosConfigurations.pilab = nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        modules = [
          ./hosts/pilab

          {
            nixpkgs.hostPlatform = "aarch64-linux";
            nixpkgs.overlays = overlays;
          }

          (
            { modulesPath, ... }:
            {
              imports = [
                "${modulesPath}/installer/sd-card/sd-image-aarch64.nix"
              ];
              sdImage.compressImage = false;
            }
          )
        ];
      };

      nixosConfigurations.x220 = nixpkgs_stable.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          home-manager.nixosModules.default
          {
            nixpkgs.overlays = overlays;
          }
          ./hosts/x220
        ];
      };

      formatter = forAllSystems (system: self.checks.${system}.pre-commit.formatter);

      checks = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          pre-commit-check = pre-commit-hooks.lib.${system}.run {
            src = ./.;
            hooks = {
              end-of-file-fixer.enable = true;
              trim-trailing-whitespace.enable = true;
              nixfmt.enable = true;
              #flake-checker.enable = true;
            };
          };
        in
        {
          pre-commit = pre-commit-check;
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
          inherit (self.checks.${system}.pre-commit) shellHook enabledPackages;
        in
        {
          default = pkgs.mkShell {
            inherit shellHook;
            buildInputs = enabledPackages;
            packages = [
              pkgs.nh
              pkgs.prek
              pkgs.sops
            ];
          };
        }
      );
    };
}
