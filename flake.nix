{
  description = "VimeWorld launcher for NixOS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];

      pkgsFor =
        system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };

      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system (pkgsFor system));
    in
    {
      packages = forAllSystems (system: pkgs: {
        vimeworld-launcher = pkgs.callPackage ./package.nix { };
        default = self.packages.${system}.vimeworld-launcher;
      });

      apps = forAllSystems (system: _: {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/vimeworld";
        };
        vimeworld = self.apps.${system}.default;
      });

      overlays.default = final: _: {
        vimeworld-launcher = final.callPackage ./package.nix { };
      };

      nixosModules.default =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          cfg = config.programs.vimeworld;
          system = pkgs.stdenv.hostPlatform.system;
        in
        {
          options.programs.vimeworld = {
            enable = lib.mkEnableOption "the VimeWorld launcher";

            package = lib.mkOption {
              type = lib.types.package;
              default = self.packages.${system}.default;
              defaultText = lib.literalExpression "vimeworld-nix.packages.\${system}.default";
              description = "VimeWorld launcher package.";
            };
          };

          config = lib.mkIf cfg.enable {
            environment.systemPackages = [ cfg.package ];
          };
        };

      homeManagerModules.default =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          cfg = config.programs.vimeworld;
          system = pkgs.stdenv.hostPlatform.system;
        in
        {
          options.programs.vimeworld = {
            enable = lib.mkEnableOption "the VimeWorld launcher";

            package = lib.mkOption {
              type = lib.types.package;
              default = self.packages.${system}.default;
              defaultText = lib.literalExpression "vimeworld-nix.packages.\${system}.default";
              description = "VimeWorld launcher package.";
            };
          };

          config = lib.mkIf cfg.enable {
            home.packages = [ cfg.package ];
          };
        };

      formatter = forAllSystems (_: pkgs: pkgs.nixfmt);
    };
}
