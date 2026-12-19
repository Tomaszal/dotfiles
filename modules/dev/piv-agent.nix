{lib, ...}: let
  socket-directory = "/run/piv-agent";
  ssh-socket = "${socket-directory}/ssh.socket";
in {
  den.schema.host.includes = [
    ({user, ...}: {
      nixos = {
        services.pcscd.enable = true;
        systemd.tmpfiles.rules = ["d ${socket-directory} 0700 ${user.userName} - -"];
        systemd.services.nix-daemon.environment.SSH_AUTH_SOCK = lib.mkDefault ssh-socket;

        # Disable default GNOME SSH agent
        services.gnome.gcr-ssh-agent.enable = false;
      };
    })
  ];

  den.default = {
    homeManager = {
      config,
      nixosConfig,
      mv,
      ...
    }: let
      piv-agent = mv.fast.versions.piv-agent."0.23.0";

      # Pinentry package which will be used
      inherit (nixosConfig.programs.gnupg.agent) pinentryPackage;

      # Exit after this period to drop transaction and key file passphrase cache, even if service is in use
      exitTimeout = "12h";

      # Exit after this period of disuse
      idleTimeout = "30m";

      # Display a notification after this period when waiting for a touch
      touchNotifyDelay = "100ms";

      # Agent types to handle
      agent = {
        ssh = true;
        gpg = true;
      };

      agentList = lib.pipe agent [
        lib.attrsets.attrsToList
        (builtins.filter ({value, ...}: value == true))
      ];
    in {
      home.packages = [piv-agent];

      systemd.user.services.piv-agent = {
        Unit.Description = "piv-agent service";

        Service.ExecSearchPath = lib.makeBinPath [
          piv-agent
          pinentryPackage
        ];

        Service.ExecStart = let
          agentIndexes =
            lib.concatImapStringsSep ";"
            (index: {name, ...}: "${name}=${toString (index - 1)}")
            agentList;
        in ''
          piv-agent serve \
            --exit-timeout=${exitTimeout} \
            --idle-timeout=${idleTimeout} \
            --touch-notify-delay=${touchNotifyDelay} \
            --agent-types=${agentIndexes}
        '';
      };

      systemd.user.sockets.piv-agent = {
        Unit.Description = "piv-agent socket activation";

        Install.WantedBy = ["sockets.target"];

        Socket.DirectoryMode = "0700";

        Socket.ListenStream = let
          agentSocket = {
            ssh = ssh-socket;
            gpg = "%t/gnupg/S.gpg-agent";
          };
        in
          map ({name, ...}: agentSocket.${name}) agentList;
      };

      # SSH integration
      systemd.user.sessionVariables.SSH_AUTH_SOCK = lib.mkIf agent.ssh "\${SSH_AUTH_SOCK:-${ssh-socket}}";
      home.sessionVariablesExtra = lib.mkIf agent.ssh ''
        if [[ -z "$SSH_AUTH_SOCK" ]]; then
          export SSH_AUTH_SOCK=${ssh-socket}
        fi
      '';

      # GPG integration
      home.file."${config.programs.gpg.homedir}/gpg.conf".text = lib.mkIf agent.gpg (lib.mkForce "no-autostart");
      services.gpg-agent.enable = lib.mkIf agent.gpg (lib.mkForce false);
    };
  };
}
