{lib, ...}: let
  socket-directory = "/run/yubikey-agent";
  ssh-socket = "${socket-directory}/ssh.socket";
in {
  perSystem = {
    pkgs,
    sources,
    ...
  }: {
    # Temporary package until yubikey-agent 0.2.0 reaches nixpkgs-unstable;
    # switch to an overrideAttrs on pkgs.yubikey-agent (keeping the touch-notification
    # suppression) and remove the nvfetcher entry once available.
    # https://github.com/NixOS/nixpkgs/pull/605248
    packages.yubikey-agent = pkgs.buildGoModule {
      inherit (sources.yubikey-agent) pname version src;

      vendorHash = "sha256-yPzy0r5ogxSE6A433OalqcGVuEvtLm+Vn2fRSXfWdk4=";

      nativeBuildInputs = [pkgs.pkg-config];
      buildInputs = [(pkgs.lib.getDev pkgs.pcsclite)];

      postPatch = ''
        substituteInPlace main.go \
          --replace-fail '"notify-send"' '"${pkgs.libnotify}/bin/notify-send"' \
          --replace-fail 'a.showNotification(waiting)' '_ = waiting'
      '';

      subPackages = ["."];
      doCheck = false;

      ldflags = [
        "-s"
        "-w"
        "-X main.Version=${sources.yubikey-agent.version}"
      ];

      meta.mainProgram = "yubikey-agent";
    };
  };

  den.schema.host.includes = [
    ({user, ...}: {
      nixos = {
        systemd.tmpfiles.rules = ["d ${socket-directory} 0700 ${user.userName} - -"];
      };
    })
  ];

  den.default = {
    nixos = {
      services.pcscd.enable = true;
      systemd.services.nix-daemon.environment.SSH_AUTH_SOCK = lib.mkDefault ssh-socket;

      # Disable default GNOME SSH agent
      services.gnome.gcr-ssh-agent.enable = false;
    };

    homeManager = {
      pkgs,
      mv,
      self',
      ...
    }: let
      inherit (self'.packages) yubikey-agent;
    in {
      home.packages =
        [yubikey-agent]
        ++ (with mv.fast.latest; [
          age-plugin-yubikey
          rage
          yubikey-manager
        ]);

      # Custom user service instead of services.yubikey-agent so nix-daemon can reach a
      # UID-independent socket and early user services inherit SSH_AUTH_SOCK.
      systemd.user.services.yubikey-agent = {
        Unit.Description = "yubikey-agent SSH agent";

        Install.WantedBy = ["default.target"];

        Service = {
          ExecStart = "${yubikey-agent}/bin/yubikey-agent -l ${ssh-socket}";
          # pinentry for PIN prompts; systemd so yubikey-agent can query session display env via systemctl --user
          Environment = [
            "PATH=${lib.makeBinPath [pkgs.pinentry-gnome3 pkgs.systemd]}"
          ];
          Restart = "on-failure";
          RestartSec = 5;
        };
      };

      systemd.user.sessionVariables.SSH_AUTH_SOCK = "\${SSH_AUTH_SOCK:-${ssh-socket}}";
      home.sessionVariablesExtra = ''
        if [[ -z "$SSH_AUTH_SOCK" ]]; then
          export SSH_AUTH_SOCK=${ssh-socket}
        fi
      '';
    };
  };
}
