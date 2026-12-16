{
  perSystem = {
    pkgs,
    sources,
    ...
  }: {
    packages.pangolin-client = pkgs.stdenv.mkDerivation {
      inherit (sources.pangolin-client) pname version src;

      nativeBuildInputs = with pkgs; [
        autoPatchelfHook
        wrapGAppsHook3
      ];
      buildInputs = with pkgs; [
        glib-networking
        gtk3
        webkitgtk_4_1
      ];

      installPhase = ''
        runHook preInstall

        mkdir -p "$out"
        cp -r bin lib share "$out"
        sed -i 's/^Name=Pangolin$/Name=Pangolin Client/' \
          "$out/share/applications/pangolin-client.desktop"
        substituteInPlace "$out/lib/systemd/system/pangolin-client.service" \
          --replace-fail /usr/bin/pangolin-client "$out/bin/pangolin-client"
        install -Dm444 etc/xdg/autostart/pangolin-client-autostart.desktop \
          "$out/etc/xdg/autostart/pangolin-client-autostart.desktop"

        runHook postInstall
      '';

      # Wails sets WEBKIT_DISABLE_DMABUF_RENDERER=1 on NVIDIA, which in WebKitGTK 2.54
      # drops to NonCompositedFrameRenderer and leaves stale popup submenus behind.
      # Keeping the accelerated compositor on via SHM avoids both the blank NVIDIA
      # DMA-BUF window and submenu ghosting (https://github.com/fosrl/windows-linux/issues/90).
      preFixup = ''
        gappsWrapperArgs+=(
          --set-default WEBKIT_DISABLE_DMABUF_RENDERER 0
          --set-default WEBKIT_DMABUF_RENDERER_FORCE_SHM 1
        )
      '';

      passthru.extensionUuid = "pangolin@pangolin.net";
      meta.platforms = ["x86_64-linux"];
    };
  };

  den.default.nixos = {
    config,
    pkgs,
    self',
    ...
  }: let
    inherit (self'.packages) pangolin-client;
  in {
    environment.systemPackages = [pangolin-client];
    environment.etc."xdg/autostart/pangolin-client-autostart.desktop".source =
      "${pangolin-client}/etc/xdg/autostart/pangolin-client-autostart.desktop";

    systemd.packages = [pangolin-client];
    systemd.services.pangolin-client = {
      wantedBy = ["multi-user.target"];
      path = [
        config.networking.resolvconf.package
        pkgs.iproute2
        pkgs.polkit
      ];
    };
  };

  den.default.homeManager = {self', ...}: {
    programs.gnome-shell.extensions = [
      {package = self'.packages.pangolin-client;}
    ];
  };
}
