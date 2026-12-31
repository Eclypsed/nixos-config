{
  inputs,
  self,
  ...
}:
{
  flake.modules.nixos.noctalia =
    { config, pkgs, ... }:
    {
      imports = [
        inputs.noctalia.nixosModules.default
        inputs.noctalia-greeter.nixosModules.default
        inputs.luciole.nixosModules.default
      ];

      programs.noctalia = {
        enable = true;
        recommendedServices.enable = true;
      };

      services.displayManager.noctalia-greeter = {
        enable = true;
        package = inputs.noctalia-greeter.packages.${pkgs.stdenv.hostPlatform.system}.default;

        # Optional configuration
        greeter-args = "";
        settings = {
          cursor = {
            theme = config.constants.cursor.name;
            inherit (config.constants.cursor) size package;
          };
        };
      };

      home-manager.sharedModules = [
        self.modules.homeManager.noctalia
      ];

      programs.luciole.enable = true;
      services.gvfs.enable = true;
    };

  flake.modules.homeManager.noctalia =
    {
      config,
      pkgs,
      ...
    }:
    {
      imports = [
        inputs.noctalia.homeModules.default
        inputs.luciole.homeModules.default
      ];

      home.packages = with pkgs; [
        jq # For plugins
      ];

      programs.noctalia = {
        enable = true;
        settings = {
          shell = {
            font_family = config.constants.fonts.sansSerif;
            avatar_path = "${config.home.homeDirectory}/.face";
            show_location = false;
            offline_mode = false;
          };
          theme = {
            mode = "dark";
            source = "community";
            builtin = "Catppuccin";
            community_palette = "Catppuccin Lavender";
            templates = {
              enable_builtin_templates = true;
              builtin_ids = [
                "luciole"
              ];
            };
          };
          location = {
            auto_locate = false;
            address = "Washington DC";
          };
          audio = {
            enable_sounds = false;
          };
          bar = {
            main = {
              enabled = true;
              position = "top";
              auto_hide = false;
              layer = "top";

              thickness = 38;
              background_opacity = 0.85;

              capsule = true;
              capsule_padding = 7.0;

              start = [
                "workspaces"
                "privacy"
              ];
              center = [ "clock" ];
              end = [
                "tray"
                "notifications"
                "clipboard"
                "caffeine"
                "wallpaper"
                "davemhammer/tailscale:status"
                "volume"
                "brightness"
                "battery"
                "control-center"
              ];
            };
          };
          widget = {
            clock = {
              format = "%H:%M %a, %b %d";
            };
            privacy = {
              hide_inactive = true;
            };
            workspaces = {
              show_labels = false;
            };
          };
          wallpaper = {
            enabled = true;
            directory = config.xdg.userDirs.extraConfig.WALLPAPERS;
          };
          backdrop = {
            enabled = true;
            blur_intensity = 0.5;
            tint_intensity = 0.3;
          };
          idle = {
            behavior_order = [
              "lock"
              "screen-off"
              "suspend"
            ];
            pre_action_fade_seconds = 0; # The pre-fade can look a bit jank when fading to lock screen
            behavior = {
              lock = {
                timeout = 300;
                action = "lock";
                enabled = true;
              };
              screen-off = {
                timeout = 450;
                action = "screen_off";
                enabled = true;
              };
              suspend = {
                timeout = 600;
                action = "suspend";
                lock_before_suspend = true;
                enabled = true;
              };
            };
          };
          plugins = {
            enabled = [ "davemhammer/tailscale" ];
            auto_update = "none";
          };
        };
      };

      programs.luciole = {
        enable = true;
        settings = {
          browser = {
            view_mode = "list";
            single_window = true;
            remember_folder_views = true;
          };
        };
      };

      xdg.portal = {
        enable = true;
        extraPortals = [
          inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
          pkgs.xdg-desktop-portal-gtk
        ];
        config = {
          common = {
            default = [ "gtk" ];
            "org.freedesktop.impl.portal.FileChooser" = [
              "luciole"
              "gtk"
            ];
          };
          gnome."org.freedesktop.impl.portal.FileChooser" = [
            "luciole"
            "gtk"
          ];
        };
      };
    };
}
