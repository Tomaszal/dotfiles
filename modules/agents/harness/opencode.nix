{
  den.aspects.dev.agents.opencode.homeManager = {mv, ...}: {
    programs.opencode = {
      enable = true;
      mutableSettings = true;
      validateFiles.cli = true;
      context = ../instructions.md;
      enableMcpIntegration = true;
      package = mv.fast.latest.opencode.eval;
      cli.tabs.mode = "off";

      settings.permission = {
        external_directory."/nix/store/**" = "allow";
        read."/nix/store/**" = "allow";
        list."/nix/store/**" = "allow";
      };

      cli.keybinds = {
        "command.palette.show" = "ctrl+o";
        "open.menu" = "none";
        "session.first" = "none";
        "session.last" = "none";
        "input.line.home" = "home";
        "input.line.end" = "end";
        "input.buffer.home" = "ctrl+home";
        "input.buffer.end" = "ctrl+end";
      };
    };

    programs.agent-skills.targets.opencode.enable = true;
  };
}
