{
  den.default.nixos = {pkgs, ...}: {
    programs.nix-ld.enable = true;

    services.envfs = {
      enable = true;

      # Keep bash resolvable when sandboxes strip PATH to /usr/bin:/bin.
      extraFallbackPathCommands = ''
        ln -s ${pkgs.bashInteractive}/bin/bash $out/bash
      '';
    };
  };
}
