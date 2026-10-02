{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ../common.nix
  ];

  system.stateVersion = "26.05";
  nixpkgs.hostPlatform = lib.mkDefault "aarch64-linux";
  boot.loader = {
    grub.enable = false;
    generic-extlinux-compatible.enable = true;
  };

  networking = {
    hostName = "pilab";
    firewall.allowedUDPPorts = [
      5353 # mDNS
    ];
  };

  systemd.network.networks."90-end0" = {
    matchConfig.Name = "end0";
    networkConfig = {
      DHCP = "yes";
    };
  };

  services.tailscale = {
    enable = true;
    extraSetFlags = [ "--ssh" ];
  };

  services.prometheus.exporters.node.enable = true;
}
