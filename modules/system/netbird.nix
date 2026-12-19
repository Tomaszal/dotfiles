{
  den.default = {
    nixos = {
      config,
      mv,
      ...
    }: let
      managementHost = "netbird.tomaszal.com";
      managementUrl = "https://${managementHost}";
      urlConfig = {
        Scheme = "https";
        Host = "${managementHost}:443";
      };
    in {
      services.resolved.enable = true;

      services.netbird = {
        package = mv.fast.latest.netbird.eval;
        ui.package = mv.fast.latest.netbird-ui.eval;
        clients.netbird = {
          port = 51820;
          interface = "wt0";
          openFirewall = true;
          environment = {
            NB_MANAGEMENT_URL = managementUrl;
            NB_ADMIN_URL = managementUrl;
          };
          # `netbird service run` ignores NB_MANAGEMENT_URL/NB_ADMIN_URL and
          # falls back to api.netbird.io unless config.json sets them directly.
          config = {
            ManagementURL = urlConfig;
            AdminURL = urlConfig;
          };
        };
      };

      systemd.services.netbird.restartTriggers = [
        config.environment.etc."netbird/config.d/50-nixos.json".source
      ];

      environment.etc."xdg/autostart/netbird.desktop".source = "${config.services.netbird.clients.netbird.wrapper}/share/applications/netbird.desktop";

      boot.kernelModules = ["wireguard"];
    };

    user.extraGroups = ["netbird"];
  };
}
