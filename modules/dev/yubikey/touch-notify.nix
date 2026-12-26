{lib, ...}: {
  den.default = {
    nixos = {
      config,
      pkgs,
      ...
    }: let
      # Emit /run/pcscd/yubikey-touch on CCID time extensions for touch-capable YubiKey commands
      # so every PIV/CCID client (yubikey-agent, age-plugin-yubikey, ykman) shares one notifier.
      ccid-touch-notify = pkgs.ccid.overrideAttrs (old: {
        patches = (old.patches or []) ++ [./ccid-touch-notify.patch];
      });
    in
      lib.mkIf config.services.pcscd.enable {
        services.pcscd.plugins = lib.mkForce [ccid-touch-notify];
      };

    homeManager = {pkgs, ...}: let
      sound = "${pkgs.sound-theme-freedesktop}/share/sounds/freedesktop/stereo/window-attention.oga";

      yubikey-touch-notify = pkgs.writeShellApplication {
        name = "yubikey-touch-notify";
        runtimeInputs = [
          pkgs.inotify-tools
          pkgs.libnotify
          pkgs.pipewire
          pkgs.systemd
        ];
        text = ''
          active_id=0

          show_notification() {
            pw-play --media-role=Notification ${lib.escapeShellArg sound} >/dev/null 2>&1 &
            local new_id
            new_id=$(
              notify-send \
                --app-name="YubiKey" \
                --icon="dialog-password" \
                --transient \
                --expire-time=15000 \
                --print-id \
                --replace-id="$active_id" \
                "YubiKey" "Waiting for YubiKey touch..." || true
            )
            if [[ "$new_id" =~ ^[0-9]+$ ]]; then
              active_id="$new_id"
            fi
          }

          close_notification() {
            if [[ "$active_id" != "0" ]]; then
              busctl --user call \
                org.freedesktop.Notifications \
                /org/freedesktop/Notifications \
                org.freedesktop.Notifications \
                CloseNotification u "$active_id" >/dev/null 2>&1 || true
              active_id=0
            fi
          }

          trap close_notification EXIT

          while [[ ! -d /run/pcscd ]]; do
            sleep 1
          done

          while read -r file; do
            [[ "$file" == "yubikey-touch" ]] || continue
            state=$(< /run/pcscd/yubikey-touch) 2>/dev/null || continue
            if [[ "$state" == "1" ]]; then
              show_notification
            else
              close_notification
            fi
          done < <(inotifywait -m -q -e close_write --format '%f' /run/pcscd)
        '';
      };
    in {
      systemd.user.services.yubikey-touch-notify = {
        Unit = {
          Description = "YubiKey CCID touch notifications";
          After = ["graphical-session.target"];
          PartOf = ["graphical-session.target"];
        };

        Install.WantedBy = ["graphical-session.target"];

        Service = {
          ExecStart = lib.getExe yubikey-touch-notify;
          Restart = "on-failure";
          RestartSec = 5;
        };
      };
    };
  };
}
