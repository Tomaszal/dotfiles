{inputs, ...}: {
  flake-file.inputs.hex = {
    url = "github:anomalyco/hex";
    inputs = {
      home-manager.follows = "home-manager";
      nixpkgs.follows = "nixpkgs";
    };
  };

  den.default.homeManager = let
    dictation-hotkey = "F19";
    paste-last-hotkey = "ctrl+alt+v";
    capture-hotkey = "F9";
  in {
    imports = [inputs.hex.homeManagerModules.hex];

    programs.hex = {
      enable = true;
      autostart = true;
      shortcut = dictation-hotkey;
      settings = {
        "capture.hotkey" = capture-hotkey;
        paste_last_hotkey = paste-last-hotkey;
        indicator_position = "bottom";
        release_microphone_while_idle = true;
        "labs.annotate_agent_tools" = true;
        "labs.clipboard_phrase" = true;
        "labs.faster_live_text" = true;
        "labs.gnome_annotate" = true;
        "labs.gnome_clipboard_restore" = true;
        "labs.live_text" = true;
        "labs.sound_alike_vocabulary" = true;
        "labs.tech_words" = true;
      };
    };

    global-shortcuts."anomaly.hex" = [
      {
        id = "dictation-${dictation-hotkey}";
        description = "Dictation";
        binding = dictation-hotkey;
      }
      {
        id = "paste-last-${builtins.replaceStrings ["ctrl+" "alt+"] ["CTRL-" "ALT-"] paste-last-hotkey}";
        description = "Paste last dictation";
        binding = builtins.replaceStrings ["ctrl+" "alt+"] ["<Control>" "<Alt>"] paste-last-hotkey;
      }
      {
        id = "capture-${capture-hotkey}";
        description = "Annotate";
        binding = capture-hotkey;
      }
    ];
  };

  den.aspects.dev.agents.homeManager = {
    config,
    lib,
    ...
  }: {
    programs.agent-skills = {
      sources.hex = {
        path = inputs.hex.outPath;
        subdir = "skills";
      };
      skills.enable = ["hex" "hex-annotate" "hex-personal-commands"];
    };

    programs.mcp = {
      enable = true;
      servers.hex = {
        command = lib.getExe config.programs.hex.package;
        args = ["mcp"];
        enabled = true;
      };
    };
  };
}
