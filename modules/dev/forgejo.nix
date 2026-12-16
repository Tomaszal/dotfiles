{
  den.aspects.dev.homeManager = {
    config,
    lib,
    mv,
    pkgs,
    ...
  }: let
    host = "forgejo.home.arpa:3030";
  in {
    home.packages = [mv.fast.latest.forgejo-cli];
    home.sessionVariables.FJ_FALLBACK_HOST = "http://${host}";

    # forgejo-cli stores default_ssh alongside API tokens in keys.json.
    home.activation.forgejo-cli-settings = lib.hm.dag.entryAfter ["writeBoundary"] (
      lib.hm.generators.mkImpureConfigMerger {
        inherit pkgs;
        format = "json";
        empty = ''{"hosts":{}}'';
        mode = "600";
        path = "${config.xdg.dataHome}/forgejo-cli/keys.json";
        staticSettings = (pkgs.formats.json {}).generate "forgejo-cli-settings.json" {
          default_ssh = [host];
        };
        jqOperation = ''
          $dynamic
          | .hosts //= {}
          | .default_ssh = (((.default_ssh // []) + $static.default_ssh) | unique)
        '';
      }
    );
  };
}
