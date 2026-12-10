{den, ...}: {
  den.aspects.dev.agents.claude-code = {
    includes = [(den.batteries.unfree ["claude-code"])];

    homeManager = {mv, ...}: {
      programs.claude-code = {
        enable = true;
        mutableSettings = true;
        enableMcpIntegration = true;
        package = with mv.tip; claude-code;
        context = ../instructions.md;
        settings = {
          attribution = false;
          disableClaudeAiConnectors = true;
          syncClaudeAiPlugins = false;
          syncClaudeAiSkills = false;
          permissions = {
            defaultMode = "auto";
            allow = ["Read(//nix/store/**)"];
          };
        };
      };

      programs.agent-skills.targets.claude.enable = true;
    };
  };
}
