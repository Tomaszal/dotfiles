{lib, ...}:
with lib; {
  den.default.homeManager = {
    config,
    lib,
    ...
  }: {
    options.custom-keybindings = mkOption {
      type = types.attrsOf (types.submodule ({name, ...}: {
        options = {
          name = mkOption {
            type = types.str;
            default = name;
          };
          command = mkOption {
            type = types.str;
          };
          binding = mkOption {
            type = types.str;
          };
          enable-in-lockscreen = mkOption {
            type = types.bool;
            default = false;
          };
        };
      }));
    };

    options.global-shortcuts = mkOption {
      type = types.attrsOf (types.listOf (types.submodule {
        options = {
          id = mkOption {type = types.str;};
          description = mkOption {type = types.str;};
          binding = mkOption {type = types.str;};
        };
      }));
      default = {};
      description = "GNOME Global Shortcuts portal bindings by application ID.";
    };

    config = let
      inherit (config) custom-keybindings global-shortcuts;
      inherit (lib.hm.gvariant) mkArray mkDictionaryEntry mkTuple mkVariant;

      path = "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings";

      settings = mapAttrs' (name: value: nameValuePair "${path}/${name}" value) custom-keybindings;

      media-keys = {
        "org/gnome/settings-daemon/plugins/media-keys".custom-keybindings =
          map (name: "/${path}/${name}/") (attrNames custom-keybindings);
      };

      formatGlobalShortcut = {
        id,
        description,
        binding,
      }:
        mkTuple [
          id
          [
            (mkDictionaryEntry ["description" (mkVariant description)])
            (mkDictionaryEntry ["shortcuts" (mkVariant [binding])])
          ]
        ];

      globalSettings =
        mapAttrs' (appId: shortcuts:
          nameValuePair "org/gnome/settings-daemon/global-shortcuts/${appId}" {
            shortcuts = mkArray "(sa{sv})" (map formatGlobalShortcut shortcuts);
          })
        global-shortcuts;
    in {
      dconf.settings = settings // media-keys // globalSettings;

      # Save portal bindings before applications start during activation.
      home.activation.dconfSettings = mkIf (global-shortcuts != {}) (
        lib.hm.dag.entryBefore ["reloadSystemd"] (mkDefault "")
      );
    };
  };
}
