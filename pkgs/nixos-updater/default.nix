{
  coreutils,
  git,
  nix,
  openssh,
  nh,
  writeShellApplication,
}:

writeShellApplication {
  name = "nixos-updater";
  runtimeInputs = [
    coreutils
    git
    openssh
    nix
    nh
  ];
  text = builtins.readFile ./nixos-updater.sh;
}
