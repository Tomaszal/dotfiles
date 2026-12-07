{den, ...}: {
  den.default = {
    includes = [(den.batteries.unfree ["spotify"])];

    homeManager = {
      pkgs,
      mv,
      ...
    }: {
      home.packages =
        (with mv.fast.latest; [obs-studio pinta vlc])
        ++ [pkgs.spotify];
    };
  };
}
