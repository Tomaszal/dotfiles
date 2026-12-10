{
  den.default = {
    nixos = {mv, ...}: {
      hardware.i2c.enable = true;
      environment.systemPackages = with mv.fast.latest; [ddcutil];
    };

    homeManager = {pkgs, ...}: let
      # TODO: Drop this pin once stable Nixpkgs packages v60 or newer with GNOME 51 support.
      brightness-control = pkgs.gnomeExtensions.brightness-control-using-ddcutil.overrideAttrs {
        version = "60";
        src = pkgs.fetchzip {
          url = "https://extensions.gnome.org/extension-data/display-brightness-ddcutilthemightydeity.github.com.v60.shell-extension.zip";
          hash = "sha256-GVneSWMhvMFtnIkewGPSviJG2liYv7YKFfYQxa976h0=";
          stripRoot = false;
        };
      };
    in {
      programs.gnome-shell.extensions = [
        {package = brightness-control;}
      ];
    };
  };
}
