{
  lib,
  config,
  options,
  pkgs,
  ...
}:
let
  cfg = config.services.prometheus.exporters.librespeed;
in
{
  options.services.prometheus.exporters.librespeed = {
    enable = lib.mkEnableOption "LibreSpeed CLI Prometheus textfile exporter";
  };

  config = lib.mkIf cfg.enable {
    systemd.services.prometheus-librespeed-exporter = {
      description = "Run LibreSpeed CLI and export metrics for Prometheus";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      path = [
        pkgs.librespeed-cli
        pkgs.jq
        pkgs.coreutils
      ];
      serviceConfig = {
        Type = "oneshot";
        DynamicUser = true;
        ProtectSystem = "full";
        ProtectHome = true;
        PrivateTmp = true;
        SupplementaryGroups = [ "${config.services.prometheus.exporters.node.group}" ];
        ReadWritePaths = [ "${config.services.prometheus.node.textfileDirectory}" ];
      };
      script = ''
        set -euo pipefail

        DIR="${config.services.prometheus.node.textfileDirectory}"
        TMP_FILE="$DIR/librespeed.prom.tmp"
        FINAL_FILE="$DIR/librespeed.prom"

        trap 'rm -f "$TMP_FILE"' EXIT
        cat <<EOF > "$TMP_FILE"
        # HELP librespeed_download_mbps Download speed in Mbps
        # TYPE librespeed_download_mbps gauge

        # HELP librespeed_upload_mbps Upload speed in Mbps
        # TYPE librespeed_upload_mbps gauge

        # HELP librespeed_ping_ms Ping latency in ms
        # TYPE librespeed_ping_ms gauge

        # HELP librespeed_jitter_ms Jitter in ms
        # TYPE librespeed_jitter_ms gauge
        EOF

        for IP_VERSION in 4 6; do
            if ! RESULT=$(librespeed-cli "-$IP_VERSION" --json | jq -e '.[0]'); then
                echo "librespeed IPv$IP_VERSION test failed" >&2
                continue
            fi

            DL=$(jq -r '.download' <<< "$RESULT")
            UL=$(jq -r '.upload' <<< "$RESULT")
            PING=$(jq -r '.ping' <<< "$RESULT")
            JITTER=$(jq -r '.jitter' <<< "$RESULT")
            SERVER=$(jq -r '.server.url' <<< "$RESULT")

            cat <<EOF >> "$TMP_FILE"
        librespeed_download_mbps{ip_version="ipv$IP_VERSION",server="$SERVER"} $DL
        librespeed_upload_mbps{ip_version="ipv$IP_VERSION",server="$SERVER"} $UL
        librespeed_ping_ms{ip_version="ipv$IP_VERSION",server="$SERVER"} $PING
        librespeed_jitter_ms{ip_version="ipv$IP_VERSION",server="$SERVER"} $JITTER
        EOF
        done

        if [[ -s "$TMP_FILE" ]]; then
            mv "$TMP_FILE" "$FINAL_FILE"
        fi
      '';
    };

    systemd.timers.prometheus-librespeed-exporter = {
      description = "Run LibreSpeed exporter hourly";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "hourly";
        Persistent = true;
        RandomizedDelaySec = "50m";
      };
    };

  };
}
