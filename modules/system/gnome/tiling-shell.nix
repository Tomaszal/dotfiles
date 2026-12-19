{
  den.default.nixos = {lib, ...}: {
    programs.dconf.profiles.user.databases = [
      {
        settings."org/gnome/shell/extensions/tilingshell" = {
          inner-gaps = lib.gvariant.mkUint32 10;
          outer-gaps = lib.gvariant.mkUint32 10;
          override-alt-tab = false;
        };
      }
    ];
  };

  den.default.homeManager = {pkgs, ...}: let
    tile = x: y: width: height: groups: {inherit x y width height groups;};
    third = 1.0 / 3;
    twoThirds = 2 * third;
  in {
    programs.gnome-shell.extensions = [{package = pkgs.gnomeExtensions.tiling-shell;}];

    # Reapply the canonical layout list on Home Manager activation.
    dconf.settings."org/gnome/shell/extensions/tilingshell".layouts-json = builtins.toJSON [
      {
        id = "50/50";
        tiles = [
          (tile 0 0 0.5 1 [1])
          (tile 0.5 0 0.5 1 [1])
        ];
      }
      {
        id = "Two-thirds left";
        tiles = [
          (tile 0 0 twoThirds 1 [1])
          (tile twoThirds 0 third 1 [1])
        ];
      }
      {
        id = "Main and two stacked";
        tiles = [
          (tile 0 0 0.5 1 [1])
          (tile 0.5 0 0.5 0.5 [1 2])
          (tile 0.5 0.5 0.5 0.5 [1 2])
        ];
      }
      {
        id = "2x2";
        tiles = [
          (tile 0 0 0.5 0.5 [1 2])
          (tile 0.5 0 0.5 0.5 [1 3])
          (tile 0 0.5 0.5 0.5 [1 2])
          (tile 0.5 0.5 0.5 0.5 [1 3])
        ];
      }
      {
        id = "Three equal columns";
        tiles = [
          (tile 0 0 third 1 [1])
          (tile third 0 third 1 [1 2])
          (tile twoThirds 0 third 1 [2])
        ];
      }
      {
        id = "25/50/25";
        tiles = [
          (tile 0 0 0.25 1 [1])
          (tile 0.25 0 0.5 1 [1 2])
          (tile 0.75 0 0.25 1 [2])
        ];
      }
    ];
  };
}
