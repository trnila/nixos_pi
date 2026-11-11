{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ../common.nix
    ./hardware-configuration.nix
  ];

  system.stateVersion = "26.05";

  boot.loader.grub = {
    enable = true;
    device = "/dev/sda";
  };

  hardware.opengl = {
    enable = true;
    driSupport32Bit = true;
  };

  networking = {
    networkmanager.enable = lib.mkForce true;
    hostName = "x220";
  };

  services = {
    xserver = {
      enable = true;

      windowManager.i3 = {
        enable = true;
      };
    };

    displayManager = {
      defaultSession = "none+i3";
      autoLogin = {
        enable = true;
        user = "daniel";
      };
    };

    pipewire = {
      enable = true;
      pulse.enable = true;
    };
  };

  users.users.daniel = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = import ../../authorized_keys.nix;
  };

  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (subject.isInGroup("wheel") &&
          action.id.startsWith("org.freedesktop.login1.")) {
        return polkit.Result.YES;
      }
    });
  '';

  environment.systemPackages = with pkgs; [ wine ];
  home-manager.users.daniel = ../../home;
}
