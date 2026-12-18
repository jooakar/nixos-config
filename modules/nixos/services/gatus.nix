{
  lib,
  config,
  ...
}:
let
  cfg = config.joona.services.gatus;
  prometheus = "http://127.0.0.1:${toString config.services.prometheus.port}";

  # Every node prometheus scrapes is covered, so a new host only needs to be
  # added as a scrape target. Each query returns the offending series, if any.
  alertOn = name: description: query: {
    inherit name;
    group = "critical";
    url = "${prometheus}/api/v1/query?query=${lib.escapeURL query}";
    interval = "1m";
    conditions = [
      "[STATUS] == 200"
      "len([BODY].data.result) == 0"
    ];
    alerts = [
      {
        type = "telegram";
        inherit description;
      }
    ];
  };
in
{
  options.joona.services.gatus.enable =
    lib.mkEnableOption "Telegram alerts on down hosts, failed units, reboots and OOM kills";

  config = lib.mkIf cfg.enable {
    age.secrets.telegram.file = ../../../secrets/host/telegram.age;

    services.gatus = {
      enable = true;
      environmentFile = config.age.secrets.telegram.path;
      settings = {
        web = {
          address = "127.0.0.1";
          port = 8081;
        };
        alerting.telegram = {
          token = "\${TELEGRAM_BOT_TOKEN}";
          id = "\${TELEGRAM_CHAT_ID}";
          default-alert = {
            failure-threshold = 2;
            send-on-resolved = true;
          };
        };
        endpoints = [
          (alertOn "down" "A host or exporter stopped answering prometheus" "up == 0")
          (alertOn "failed-units" "A systemd unit failed" ''node_systemd_unit_state{state="failed"} == 1'')
          (alertOn "rebooted" "A host booted in the last 15 minutes" "time() - node_boot_time_seconds < 900")
          (alertOn "oom-kill" "The kernel OOM killed a process" "increase(node_vmstat_oom_kill[5m]) > 0")
        ];
      };
    };
  };
}
