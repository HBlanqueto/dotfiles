{
  writeShellApplication,
  nix,
  git,
}:

writeShellApplication {
  name = "rebuild-nixos";
  runtimeInputs = [
    nix
    git
  ];
  text = builtins.readFile ./rebuild-nixos.sh;

  meta = {
    description = "Safe nixos-rebuild wrapper";
    mainProgram = "rebuild-nixos";
  };
}
