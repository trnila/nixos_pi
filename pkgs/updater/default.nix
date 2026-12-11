{
  coreutils,
  curl,
  git,
  nix,
  writeShellApplication,
}:

writeShellApplication {
  name = "nixos-pi-updater";
  runtimeInputs = [
    coreutils
    curl
    git
    nix
  ];
  text = builtins.readFile ./update.sh;
}
