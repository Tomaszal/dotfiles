{
  den.default.homeManager = {mv, ...}: {
    home.packages = with mv.fast.latest; [obs-studio pinta vlc];
  };
}
