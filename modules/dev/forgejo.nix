{
  perSystem = {
    pkgs,
    sources,
    ...
  }: {
    packages.forgejo-cli-ex = pkgs.rustPlatform.buildRustPackage {
      inherit (sources.forgejo-cli-ex) pname src;
      version = "${sources.forgejo-cli-ex.date}-${builtins.substring 0 7 sources.forgejo-cli-ex.version}";

      cargoHash = "sha256-zfi5ItIaegTD8lU5a2kWzy7FGP7zuTWTwKnS2ydpcpk=";

      nativeBuildInputs = [pkgs.pkg-config];
      buildInputs = [
        pkgs.libgit2
        pkgs.openssl
        pkgs.zlib
      ];

      preCheck = ''
        export SSL_CERT_FILE=${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt
      '';

      meta.mainProgram = "fj-ex";
    };
  };

  den.aspects.dev.homeManager = {
    config,
    lib,
    mv,
    pkgs,
    self',
    ...
  }: let
    host = "forgejo.tomaszal.com";
    sshDomain = "forgejo.home.arpa";
    sshPort = 2222;
    sshHost = "${sshDomain}:${toString sshPort}";
  in {
    home.packages = [
      mv.fast.latest.forgejo-cli
      self'.packages.forgejo-cli-ex
    ];
    home.sessionVariables.FJ_FALLBACK_HOST = "https://${host}";

    programs.ssh.settings.${host} = {
      HostName = sshDomain;
      Port = sshPort;
      User = "git";
    };

    # forgejo-cli stores aliases and default_ssh alongside API tokens in keys.json.
    # fj resolves HostName from ~/.ssh/config, so alias both with and without the SSH port.
    home.activation.forgejo-cli-settings = lib.hm.dag.entryAfter ["writeBoundary"] (
      lib.hm.generators.mkImpureConfigMerger {
        inherit pkgs;
        format = "json";
        empty = ''{"hosts":{}}'';
        mode = "600";
        path = "${config.xdg.dataHome}/forgejo-cli/keys.json";
        staticSettings = (pkgs.formats.json {}).generate "forgejo-cli-settings.json" {
          aliases = {
            ${sshDomain} = host;
            ${sshHost} = host;
          };
          default_ssh = [host];
        };
        jqOperation = ''
          $dynamic
          | .hosts //= {}
          | .aliases = ((.aliases // {}) * $static.aliases)
          | .default_ssh = (((.default_ssh // []) + $static.default_ssh) | unique)
        '';
      }
    );
  };
}
