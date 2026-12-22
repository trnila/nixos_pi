{
  lib,
  config,
  options,
  ...
}:

{
  options.services.prometheus.node.textfileDirectory = lib.mkOption {
    type = lib.types.path;
    default = "/run/prometheus-node-exporter/textfile";
    description = "Node exporter textfile collector directory.";
  };

  config.systemd.tmpfiles.rules = [
    "d ${config.services.prometheus.node.textfileDirectory} 0775 ${config.services.prometheus.exporters.node.user} ${config.services.prometheus.exporters.node.group} -"
  ];

  config.services.prometheus.exporters.node = {
    enabledCollectors = [ "textfile" ];
    extraFlags = [
      "--collector.textfile.directory=${config.services.prometheus.node.textfileDirectory}"
    ];
  };
}
