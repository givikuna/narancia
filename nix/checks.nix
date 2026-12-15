{
  pkgs,
  narancia,
}:
{
  smoke-test =
    pkgs.runCommand "narancia-smoke-test"
      {
        nativeBuildInputs = [ pkgs.git ];
        NARANCIA_BIN = "${narancia}/bin/narancia";
      }
      ''
        bash ${./scripts/smoke-test.sh}
      '';
}
