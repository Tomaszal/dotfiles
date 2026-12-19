{
  den.aspects.dev.agents.antigravity.homeManager = {
    config,
    inputs',
    lib,
    pkgs,
    ...
  }: let
    storeReadRule = "read_file(${builtins.storeDir})";
    mergeSettings = file: settings: jqOperation:
      lib.hm.generators.mkImpureConfigMerger {
        inherit pkgs jqOperation;
        format = "json";
        empty = "{}";
        mode = "600";
        path = "${config.home.homeDirectory}/.gemini/${file}";
        staticSettings = (pkgs.formats.json {}).generate "antigravity-${baseNameOf file}" settings;
      };
  in {
    home.packages = [inputs'.llm-agents.packages.antigravity-cli];
    home.file.".gemini/config/AGENTS.md".source = ../instructions.md;
    programs.agent-skills.targets.antigravity.enable = true;

    # agy acp reads file grants and AI credit fallback from the shared config.
    home.activation.antigravity-shared-settings = lib.hm.dag.entryAfter ["writeBoundary"] (
      mergeSettings "config/config.json" {
        userSettings = {
          globalPermissionGrants.allow = [storeReadRule];
          useAiCredits = true;
        };
      } ''
        $dynamic * $static
        | .userSettings.globalPermissionGrants.allow = (
            (($dynamic.userSettings.globalPermissionGrants.allow // [])
              + $static.userSettings.globalPermissionGrants.allow) | unique
          )
      ''
    );

    home.activation.antigravity-cli-settings = lib.hm.dag.entryAfter ["antigravity-shared-settings"] (
      mergeSettings "antigravity-cli/settings.json" {
        agentMode = "auto";
        enableTerminalSandbox = true;
        toolPermission = "proceed-in-sandbox";
      } ''
        $dynamic * $static
        | if (.permissions.allow | type) == "array" then
            .permissions.allow -= [${builtins.toJSON storeReadRule}]
          else . end
      ''
    );
  };
}
