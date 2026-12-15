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
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          inherit (pkgs) lib;
          livescript = gvpkgs.packages.${system}.livescript;

          narancia = pkgs.buildNpmPackage {
            pname = "narancia";
            version = lib.strings.trim (builtins.readFile ./.version);

            src = lib.cleanSourceWith {
              src = lib.cleanSource ./.;
              filter =
                path: _type:
                let
                  baseName = baseNameOf (toString path);
                in
                !(builtins.elem baseName [
                  "node_modules"
                  ".direnv"
                  "dist"
                  "result"
                ]);
            };

            npmDepsHash = "sha256-PIyahTUfQbI8+Ng3Y63gx38Dpjf+3GzBWwY5/LerMyY=";
            dontNpmBuild = true;
            makeCacheWritable = true;

            nativeBuildInputs = [
              livescript
              pkgs.makeWrapper
            ];

            buildPhase = ''
              runHook preBuild
              set -euo pipefail

              mkdir -p dist
              lsc -c --no-header -o dist main.ls

              while IFS= read -r file; do
                out_dir="dist/$(dirname "$file")"
                mkdir -p "$out_dir"
                lsc -c --no-header -o "$out_dir" "$file"
              done < <(find lib src -type f -name '*.ls')

              runHook postBuild
            '';

            installPhase = ''
              runHook preInstall

              mkdir -p "$out/lib/narancia" "$out/bin"
              cp -r dist/* "$out/lib/narancia/"
              if [ -d node_modules ]; then
                cp -r node_modules "$out/lib/narancia/"
              fi

              makeWrapper "${pkgs.nodejs}/bin/node" "$out/bin/narancia" \
                --add-flags "$out/lib/narancia/main.js" \
                --suffix PATH : "${lib.makeBinPath [ pkgs.git ]}"

              runHook postInstall
            '';

            meta = {
              description = "File tree generator written in LiveScript";
              license = lib.licenses.mit;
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
          program = nixpkgs.lib.getExe self.packages.${system}.narancia;
        };
        default = self.apps.${system}.narancia;
      });

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          livescript = gvpkgs.packages.${system}.livescript;
          mkScript = mk-script.lib.mkScript pkgs {
            src = ./.;
            customInterpreters = {
              "ls" = "${livescript}/bin/lsc";
            };
          };
        in
        {
          default = pkgs.mkShell {
            packages = [
              livescript
              pkgs.nodejs
              pkgs.git

              (mkScript "narancia-build" "scripts/build.lisp")
              (mkScript "narancia-sync-ver" "scripts/sync-ver.lisp")
              (mkScript "narancia-prefetch-npm-deps" "scripts/prefetch-npm-deps.sh")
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
          smoke-test = pkgs.runCommand "narancia-smoke-test" { nativeBuildInputs = [ pkgs.git ]; } ''
            set -euo pipefail

            # 1. JSON tree rendering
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

            mkdir -p repo/sub
            cd repo
            touch tracked.txt untracked.txt sub/nested.txt
            git init -q
            git config user.email "test@example.com"
            git config user.name "Test"
            git add tracked.txt sub/nested.txt
            git commit -qm "init"

            ${narancia}/bin/narancia --git > git.txt
            grep -q "tracked.txt" git.txt
            ! grep -q "untracked.txt" git.txt
            ! grep -q "\.git" git.txt

            ${narancia}/bin/narancia --git --file
            test -f narancia.txt
            grep -q "tracked.txt" narancia.txt

            printf '{"ignoreFiles":["tracked.txt"]}\n' > .narancia.json
            ! ${narancia}/bin/narancia | grep -q "tracked.txt"
            ${narancia}/bin/narancia --override | grep -q "tracked.txt"

            touch "$out"
          '';
        }
      );
    };
}
