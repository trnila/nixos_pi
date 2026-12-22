{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/master";
  inputs.nixpkgs_stable.url = "github:NixOS/nixpkgs/nixos-26.11";
  inputs.nextbike.url = "github:trnila/nextbike_rides_viewer";
  inputs.assistant.url = "github:trnila/assistant";
  inputs.home-manager = {
    url = "github:nix-community/home-manager/release-26.11";
    inputs.nixpkgs.follows = "nixpkgs_stable";
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs_stable,
      home-manager,
      nextbike,
      assistant,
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

      devShells = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
        in
        {
          default = pkgs.mkShell {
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
