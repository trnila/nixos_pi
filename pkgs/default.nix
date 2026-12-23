final: prev: {
  nixos-updater = final.callPackage ./nixos-updater { };
  pilab-stl = prev.callPackage ./pilab-stl { };
}
