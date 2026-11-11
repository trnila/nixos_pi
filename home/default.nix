{
  config,
  pkgs,
  lib,
  ...
}:
let
  mod = "Mod1";
in
{
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    dmenu
    i3lock
    i3status-rust
    font-awesome

    chromium
    alacritty
    pavucontrol
  ];

  programs.i3status-rust = {
    enable = true;

    bars.default = {
      icons = "awesome4";
      theme = "srcery";

      blocks = [
        {
          block = "cpu";
          info_cpu = 20;
          warning_cpu = 50;
          critical_cpu = 90;
          format = " $icon $barchart $utilization ";
        }

        {
          block = "memory";
          format = " $icon $mem_total_used_percents.eng(w:2) ";
        }

        {
          block = "disk_space";
          path = "/";
          info_type = "available";
          alert_unit = "GB";
          interval = 20;
          warning = 20.0;
          alert = 10.0;
          format = " $icon $available.eng(w:2) ";
        }

        {
          block = "battery";
          format = " $icon $percentage ";
        }

        {
          block = "sound";
          click = [
            {
              button = "left";
              cmd = "pavucontrol";
            }
          ];
        }

        {
          block = "time";
          interval = 5;
          format = " $timestamp.datetime(f:'%a %d/%m %R') ";
        }
      ];
    };
  };

  xsession.windowManager.i3 = {
    enable = true;

    config = {
      modifier = mod;
      terminal = "alacritty";
      bars = [
        {
          statusCommand = "${pkgs.i3status-rust}/bin/i3status-rs ~/.config/i3status-rust/config-default.toml";
          position = "top";
          colors = {
            background = "#1C1B19";
          };
        }
      ];

      keybindings = lib.mkOptionDefault {
        "${mod}+Tab" = "workspace back_and_forth";
      };
    };

    extraConfig = "
      new_window 1pixel
	  ";
  };
}
