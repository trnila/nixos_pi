{ pkgs, ... }

:

{
  imports = [
    ../modules/node_exporter.nix
    ../modules/librespeed_exporter.nix
    ../modules/nixos-updater.nix
  ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  fileSystems."/".options = [ "noatime" ];

  boot.tmp.useTmpfs = true;
  boot.kernelParams = [
    "usb-storage.quirks=152d:1576:u"
  ];

  services.journald.storage = "volatile";

  services.earlyoom.enable = true;
  systemd.oomd.enable = false;

  networking.networkmanager.enable = false;
  networking.useNetworkd = true;
  networking.firewall.enable = true;

  time.timeZone = "Europe/Prague";

  environment.systemPackages = with pkgs; [
    vim
    wget
    htop
    ncdu
    ripgrep
    tio
    dtc
    tmux
    git
    python3
    gcc
    rsync
    strace
    file
    dix
  ];

  services.openssh.enable = true;
  services.openssh.settings.PermitRootLogin = "prohibit-password";
  services.openssh.settings.PasswordAuthentication = false;
  users.users.root.openssh.authorizedKeys.keys = import ../authorized_keys.nix;
}
