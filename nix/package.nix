{
  pkgs,
  livescript,
  systems,
  root,
}:
let
  inherit (pkgs) lib;
in
pkgs.buildNpmPackage {
  pname = "narancia";
  version = lib.strings.trim (builtins.readFile (root + "/.version"));

  src = lib.cleanSourceWith {
    src = lib.cleanSource root;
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

  npmDepsHash = "sha256-8rCYkWW4/0b9loFfAfMYc2zizM87gPdSN2lmao95D6k=";
  dontNpmBuild = true;
  makeCacheWritable = true;

  nativeBuildInputs = [
    livescript
    pkgs.makeWrapper
  ];

  buildPhase = ''
    runHook preBuild
    bash ${./scripts/build.sh}
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    (
      export NODEJS_BIN="${pkgs.nodejs}/bin/node"
      export GIT_BIN_PATH="${lib.makeBinPath [ pkgs.git ]}"
      source ${./scripts/install.sh}
    )
    runHook postInstall
  '';

  meta = {
    description = "File tree generator written in LiveScript";
    license = lib.licenses.mit;
    mainProgram = "narancia";
    platforms = systems;
  };
}
