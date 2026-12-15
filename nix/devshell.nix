{
  pkgs,
  livescript,
  mk-script,
  root,
}:
let
  mkScript = mk-script.lib.mkScript pkgs {
    src = root;
    customInterpreters = {
      "ls" = "${livescript}/bin/lsc";
      "coffee" = "${pkgs.coffeescript}/bin/coffee";
    };
  };
in
pkgs.mkShell {
  packages = [
    livescript
    pkgs.nodejs
    pkgs.git
    pkgs.coffeescript

    (mkScript "narancia-build" "scripts/build.lisp")
    (mkScript "narancia-sync-ver" "scripts/sync-ver.lisp")
    (mkScript "narancia-prefetch-npm-deps" "scripts/prefetch-npm-deps.sh")
    (mkScript "narancia-smoke-test" "scripts/smoke-test.coffee")
    (mkScript "narancia-compile-and-build" "scripts/compile-and-build.sh")
    (mkScript "narancia-bump-ber" "scripts/bump-ver.nu")
  ];
}
