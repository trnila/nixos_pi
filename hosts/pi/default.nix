{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ../common.nix
    ./octoprint.nix
    ./home-assistant.nix
    ./lunch.nix
    ./thelounge.nix
    ./nextbike-rides-viewer.nix
    ./monitoring.nix
    ./silverbullet.nix
    ./part-db.nix
    ./traefik.nix
  ];

  system.stateVersion = "26.05";

  hardware.enableRedistributableFirmware = lib.mkForce false;
  hardware.deviceTree.enable = true;
  hardware.deviceTree.overlays = [
    {
      name = "disable-bt-and-enable-serial";
      dtsFile = ../../dts/disable-bt-and-enable-serial.dts;
    }
  ];
  hardware.bluetooth.enable = true;

  boot.loader.grub.enable = false;
  boot.loader.generic-extlinux-compatible.enable = true;

  networking.hostName = "pi";
  systemd.network.networks."90-end0" = {
    matchConfig.Name = "end0";
    address = [
      "192.168.1.3/24"
      "2001:470:5816::1:1/64"
    ];
    networkConfig = {
      DHCP = "yes";
    };
  };
  networking.firewall.allowedUDPPorts = [
    5353 # mDNS
  ];

  services.tailscale = {
    enable = true;
    extraSetFlags = [ "--ssh" ];
  };

  services.prometheus.exporters.node.enable = true;

  environment.systemPackages = with pkgs; [
    updater
  ];
  systemd.services.nixos-pi-updater = {
    description = "Run the NixOS Pi updater script";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.updater}/bin/nixos-pi-updater";
    };
  };

  systemd.timers.nixos-pi-updater = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*-*-* 03:00:00";
      Persistent = true;
      RandomizedDelaySec = "15min";
    };
  };
}
