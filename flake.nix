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
  inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };
  inputs.topiary = {
    url = "github:topiary/topiary";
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
      sops-nix,
      topiary,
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
      modules = [
        sops-nix.nixosModules.default
      ];
      assistantTag = assistant.rev;
    in
    {
      pkgs = forAllSystems pkgsFor;

      nixosConfigurations.pi = nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        specialArgs = {
          inherit assistantTag;
        };
        modules = modules ++ [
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
        modules = modules ++ [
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
        modules = modules ++ [
          home-manager.nixosModules.default
          {
            nixpkgs.overlays = overlays;
          }
          ./hosts/x220
        ];
      };

      formatter = forAllSystems (system: self.checks.${system}.pre-commit.formatter);

      checks = forAllSystems (system: {
        pre-commit =
          let
            pkgs = import nixpkgs { inherit system; };
            topiaryLib = topiary.lib.${system};
            topiary-openscad = topiaryLib.wrapWithConfig {
              package = pkgs.topiary;
              config = topiaryLib.prefetchLanguages {
                languages.openscad = topiaryLib.defaultConfig.languages.openscad;
              };
            };
          in
          pre-commit-hooks.lib.${system}.run {
            src = ./.;
            hooks = {
              end-of-file-fixer.enable = true;
              trim-trailing-whitespace.enable = true;
              nixfmt.enable = true;
              #flake-checker.enable = true;
              topiary-openscad = {
                enable = true;
                name = "openscad format";
                entry = "${topiary-openscad}/bin/topiary format";
                language = "system";
                files = "\\.scad$";
              };
            };
          };
      });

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
