{
  den.default.homeManager = {
    config,
    lib,
    mv,
    pkgs,
    ...
  }: {
    home.packages = [mv.fast.latest.spotifast];

    # Spotifast writes preferences and account metadata to the same JSON file.
    home.activation.spotifast-settings = lib.hm.dag.entryAfter ["writeBoundary"] (
      lib.hm.generators.mkImpureConfigMerger {
        inherit pkgs;
        format = "json";
        empty = "{}";
        mode = "600";
        path = "${config.xdg.configHome}/spotifast/settings.json";
        jqOperation = "$dynamic * $static";
        staticSettings = (pkgs.formats.json {}).generate "spotifast-settings.json" {
          check_for_updates = false;
          custom_titlebar = true;
          soloist_enabled = true;
          tray_icon = "white";
          update_automatically = false;
        };
      }
    );
  };
}
