{
  den.aspects.sweet-home-3d.homeManager = {
    pkgs,
    mv,
    sources,
    ...
  }: let
    # Run the X11 application through xpra to avoid the severe XWayland lag
    # observed on the NVIDIA host without requiring a separate X11 desktop.
    launcher = pkgs.writeShellApplication {
      name = "sweethome3d";
      text = ''
        # The bundled 1.5.2 renderer avoids an NVIDIA GLX context failure.
        printf -v childCommand '%q ' \
          ${pkgs.coreutils}/bin/env \
          "JAVA_TOOL_OPTIONS=''${JAVA_TOOL_OPTIONS:+$JAVA_TOOL_OPTIONS }-Dcom.eteks.sweethome3d.j3d.version=1.5.2" \
          "${pkgs.sweethome3d}/bin/sweethome3d" \
          "$@"
        exec ${mv.fast.latest.xpra}/bin/xpra seamless \
          --backend=x11 \
          --opengl=no \
          --input-devices=xi \
          --clipboard=no \
          --pulseaudio=no \
          --speaker=no \
          --microphone=no \
          --printing=no \
          --webcam=no \
          --mdns=no \
          --start-child="$childCommand" \
          --exit-with-children=yes \
          --attach=yes
      '';
    };

    application = pkgs.symlinkJoin {
      name = "sweethome3d-xpra";
      paths = [pkgs.sweethome3d];
      postBuild = ''
        rm "$out/bin/sweethome3d"
        ln -s "${launcher}/bin/sweethome3d" "$out/bin/sweethome3d"
      '';
    };
  in {
    home.packages = [application];

    home.file.".eteks/sweethome3d/plugins/sh3d-mcp-plugin-${sources.sweethome3d-mcp-plugin.version}.sh3p".source = sources.sweethome3d-mcp-plugin.src;
  };
}
