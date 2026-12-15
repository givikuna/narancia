{
  description = "narancia - File tree generator written in LiveScript";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    gvpkgs-flake.url = "github:givikuna/gvpkgs";
    mk-script.url = "github:givikuna/nix-mkScript";
  };

  outputs =
    {
      self,
      nixpkgs,
      gvpkgs-flake,
      mk-script,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system);
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          livescript = gvpkgs-flake.packages.${system}.livescript;

          narancia = pkgs.stdenvNoCC.mkDerivation {
            pname = "narancia";
            version = "0.1.0";
            src = pkgs.lib.cleanSource ./.;

            nativeBuildInputs = [
              livescript
              pkgs.makeWrapper
            ];

            buildPhase = ''
              runHook preBuild
              mkdir -p dist
              lsc -c --no-header -o dist main.ls
              find lib src -name '*.ls' | while IFS= read -r file; do
                out_dir="dist/$(dirname "$file")"
                mkdir -p "$out_dir"
                lsc -c --no-header -o "$out_dir" "$file"
              done
              runHook postBuild
            '';

            installPhase = ''
              runHook preInstall
              mkdir -p "$out/lib/narancia" "$out/bin"
              cp -r dist/* "$out/lib/narancia/"
              makeWrapper "${pkgs.nodejs}/bin/node" "$out/bin/narancia" \
                --add-flags "$out/lib/narancia/main.js" \
                --suffix PATH : "${pkgs.lib.makeBinPath [ pkgs.git ]}"
              runHook postInstall
            '';

            meta = with pkgs.lib; {
              description = "File tree generator written in LiveScript";
              license = licenses.mit;
              mainProgram = "narancia";
              platforms = systems;
            };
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
          program = "${self.packages.${system}.narancia}/bin/narancia";
        };
        default = self.apps.${system}.narancia;
      });

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          gvpkgs = gvpkgs-flake.packages.${system};
          mkScript = mk-script.lib.mkScript pkgs { };
        in
        {
          default = pkgs.mkShell {
            packages = [
              gvpkgs.livescript

              pkgs.nodejs
              pkgs.git

              (mkScript "narancia-build" "scripts/build.lisp")
              (mkScript "narancia-sync-ver" "scripts/sync-ver.lisp")
            ];
          };
        }
      );

      checks = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          narancia = self.packages.${system}.narancia;
        in
        {
          smoke-test = pkgs.runCommand "narancia-smoke-test" { } ''
            cat > tree.json << 'EOF'
            {
              ".acrithis": {
                "acrithis.db": null,
                "store": {
                  "<aa>": {
                    "<hash>": {
                      "source.lean": null,
                      "doc.md": null,
                      "meta.json": null
                    }
                  },
                  "...": null
                },
                "cache": {
                  "olean": {
                    "<hash>.olean": null
                  }
                }
              }
            }
            EOF

            ${narancia}/bin/narancia --from-json tree.json > out.txt
            grep -q "├── acrithis.db" out.txt
            grep -q "└── <hash>.olean" out.txt
            touch "$out"
          '';
        }
      );
    };
}
