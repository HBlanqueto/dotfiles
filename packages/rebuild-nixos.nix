{
  writeShellApplication,
  nix,
  git,
  jq,
}:

writeShellApplication {
  name = "rebuild-nixos";
  runtimeInputs = [
    nix
    git
    jq
  ];
  text = builtins.readFile ./rebuild-nixos.sh;

  meta = {
    description = "Safe nixos-rebuild wrapper";
    mainProgram = "rebuild-nixos";
  };
}
