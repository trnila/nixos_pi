{
  lib,
  config,
  options,
  pkgs,
  ...
}:
let
  cfg = config.services.nixos-updater;
in
{
  options.services.nixos-updater = {
    enable = lib.mkEnableOption "Nixos Updater";
  };

  config = lib.mkIf cfg.enable {
    sops.secrets.nixos-updater-ssh-key = { };

    systemd.services.nixos-updater = {
      description = "Update nixos flake inputs and switch system configuration";
      restartIfChanged = false;
      stopIfChanged = false;
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.nixos-updater}/bin/nixos-updater ${config.sops.secrets.nixos-updater-ssh-key.path}";
      };
    };

    systemd.timers.nixos-updater = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "*-*-* 03:00:00";
        Persistent = true;
        RandomizedDelaySec = "15min";
      };
    };
  };
}
