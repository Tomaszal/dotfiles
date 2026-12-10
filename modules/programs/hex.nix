{inputs, ...}: {
  flake-file.inputs.hex = {
    url = "github:anomalyco/hex";
    inputs = {
      home-manager.follows = "home-manager-unstable";
      nixpkgs.follows = "nixpkgs";
    };
  };

  den.default.homeManager = {
    imports = [inputs.hex.homeManagerModules.hex];

    programs.hex = {
      enable = true;
      autostart = true;
      shortcut = "F19";
    };

    global-shortcuts."anomaly.hex" = [
      {
        id = "dictation-F19";
        description = "Dictation";
        binding = "F19";
      }
      {
        id = "paste-last-CTRL-ALT-v";
        description = "Paste last dictation";
        binding = "<Control><Alt>v";
      }
      {
        id = "capture-F9";
        description = "Annotate";
        binding = "F9";
      }
    ];
  };
}
