{lib, ...}: {
  den.default.homeManager = {
    pkgs,
    mv,
    ...
  }: let
    # TODO: Use the packaged extension once it includes the GNOME 51 input and window fixes.
    # https://github.com/mijorus/smile-gnome-extension/pull/24
    smile-extension = pkgs.gnomeExtensions.smile-complementary-extension.overrideAttrs (old: {
      src = pkgs.fetchFromGitHub {
        owner = "mijorus";
        repo = "smile-gnome-extension";
        rev = "b12894c0bb2ebd437eb08f763b6a8b9c26c01cf9";
        hash = "sha256-6BZESqgvdMxqo+gpeXfjrv/Abv9gqaLAzwCOIpMm2Lo=";
      };
      # Always-on-top prevents wl-copy's helper window from getting focus on GNOME Wayland.
      # https://github.com/mijorus/smile-gnome-extension/issues/25
      postPatch =
        (old.postPatch or "")
        + ''
          substituteInPlace extension.js --replace-fail '            window.make_above();' ""
        '';
    });
  in {
    programs.gnome-shell.extensions = [
      {package = smile-extension;}
    ];

    custom-keybindings.smile = {
      command = lib.getExe' mv.fast.latest.smile "smile";
      binding = "<Super>period";
    };
  };
}
