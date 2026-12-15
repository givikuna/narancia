{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    mk-script.url = "github:givikuna/nix-mkScript";

    gvpkgs.url = "github:givikuna/gvpkgs";
  };

  outputs =
    {
      self,
      nixpkgs,
      gvpkgs,
      mk-script,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      root = ./.;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          livescript = gvpkgs.packages.${system}.livescript;
          narancia = import ./nix/package.nix {
            inherit
              pkgs
              livescript
              systems
              root
              ;
          };
        in
        {
          inherit narancia;
          default = narancia;
        }
      );

      apps = forAllSystems (system: {
        narancia = {
          type = "app";
          program = nixpkgs.lib.getExe self.packages.${system}.narancia;
        };
        default = self.apps.${system}.narancia;
      });

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          livescript = gvpkgs.packages.${system}.livescript;
        in
        {
          default = import ./nix/devshell.nix {
            inherit
              pkgs
              livescript
              mk-script
              root
              ;
          };
        }
      );

      checks = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          narancia = self.packages.${system}.narancia;
        in
        import ./nix/checks.nix {
          inherit pkgs narancia;
        }
      );
    };
}
