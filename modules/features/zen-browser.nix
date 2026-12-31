{
  inputs,
  ...
}:
{
  flake.modules.homeManager.zen-browser =
    {
      pkgs,
      config,
      lib,
      ...
    }:
    {
      imports = [
        inputs.zen-browser.homeModules.twilight
      ];

      # setAsDefaultBrowser (below) claims the web types; these are the ones it leaves out
      xdg.mimeApps.defaultApplications = {
        "application/pdf" = [ "zen-twilight.desktop" ];
        "application/x-xpinstall" = [ "zen-twilight.desktop" ];
      };

      # Pins are only merged into an existing session file, which Zen doesn't write until its first
      # run, so a new profile would open without them. Seed one holding just the space Zen would
      # have created itself (it discards sessions that have none). prefs.js means Zen has already
      # run, in which case a missing session is left for Zen to recover from its own backups.
      home.activation.seedZenProfile =
        let
          profileDir = "${config.programs.zen-browser.profilesPath}/${config.home.username}";
          session = pkgs.writeText "zen-initial-session.json" (
            builtins.toJSON {
              spaces = [
                {
                  uuid = "{b5a1c2f0-7d43-4e8b-9c16-3f2e8d0a6b71}";
                  name = "Space";
                  containerTabId = 0;
                  theme = {
                    type = "gradient";
                    gradientColors = [ ];
                    opacity = 0.5;
                    texture = 0;
                  };
                }
              ];
            }
          );
          # Without a last version, Zen announces "Update Complete!" on a brand new profile
          prefs = pkgs.writeText "zen-initial-prefs.js" ''
            user_pref("zen.updates.last-version", "${config.programs.zen-browser.package.version}");
          '';
        in
        lib.hm.dag.entryBetween [ "zen-browser-${config.home.username}" ] [ "writeBoundary" ] ''
          if [[ ! -e "${profileDir}/prefs.js" && ! -e "${profileDir}/zen-sessions.jsonlz4" ]]; then
            run mkdir -p "${profileDir}"
            run ${lib.getExe pkgs.mozlz4a} ${session} "${profileDir}/zen-sessions.jsonlz4"
            run install -m 600 ${prefs} "${profileDir}/prefs.js"
          fi
        '';

      programs.zen-browser =
        let
          mkPluginUrl = id: "https://addons.mozilla.org/firefox/downloads/latest/${id}/latest.xpi";

          mkExtensionEntry =
            {
              id,
              pinned ? false,
            }:
            let
              base = {
                install_url = mkPluginUrl id;
                installation_mode = "force_installed";
              };
            in
            if pinned then base // { default_area = "navbar"; } else base;

          inherit (config.constants) eclypsecloud;

          mkExtensionSettings = builtins.mapAttrs (
            _: entry: if builtins.isAttrs entry then entry else mkExtensionEntry { id = entry; }
          );
        in
        {
          enable = true;
          setAsDefaultBrowser = true;
          languagePacks = [ "en-US" ];
          policies = {
            DefaultDownloadDirectory = config.xdg.userDirs.download;
            DisableFirefoxAccounts = true;
            DisableFirefoxStudies = true;
            DisablePocket = true;
            DisableProfileImport = true;
            DisableProfileRefresh = true;
            DisableTelemetry = true;
            DisplayBookmarksToolbar = "never";
            DontCheckDefaultBrowser = true;
            EnableTrackingProtection = {
              Value = true; # Tracking protection is enabled by default in both the regular browser and private browsing
              Locked = true; # Whether or not a user can change tracking protection
              Cryptomining = true; # Block cryptomining scripts
              Fingerprinting = true; # Block fingerprinting scripts
              EmailTracking = true; # Block email tracking pixels and scripts
            };
            ExtensionSettings = mkExtensionSettings {
              "uBlock0@raymondhill.net" = mkExtensionEntry {
                id = "ublock-origin";
                pinned = true;
              };
              "{446900e4-71c2-419f-a6a7-df9c091e268b}" = "bitwarden-password-manager";
              "enhancerforyoutube@maximerf.addons.mozilla.org" = "enhancer-for-youtube";
            };
            FirefoxHome = {
              Search = true;
              TopSites = true;
              SponsoredTopSites = false;
              Highlights = false;
              Pocket = false;
              Stories = false;
              SponsoredPocket = false;
              SponsoredStories = false;
              Snippets = true;
              Locked = true;
            };
            FirefoxSuggest = {
              WebSuggestions = true;
              SponsoredSuggestions = false;
              ImproveSuggest = false;
              Locked = true;
            };
            OfferToSaveLogins = false;
            OverrideFirstRunPage = "";
            PasswordManagerEnabled = false;
            PopupBlocking = {
              Default = false;
              Locked = true;
            };
            PrimaryPassword = false;
            SearchBar = "unified";
            ShowHomeButton = true;
            SkipTermsOfUse = true;
          };
          profiles.${config.home.username} = {
            id = 0;
            name = "${config.home.username}";
            isDefault = true;
            settings = {
              # Auto-enable extensions
              "extensions.autoDisableScopes" = 0;
              # Skip the setup wizard, which also creates the "zen basics" folder when it finishes
              "zen.welcome-screen.seen" = true;
              # Privacy policy tab opened on first run, which OverrideFirstRunPage doesn't cover
              "startup.homepage_welcome_url.additional" = "";
              # Make the window background (sidebar and the border around the page) transparent so
              # niri can blur behind it. Page content stays opaque since
              # browser.tabs.allow_transparent_browser is left off.
              "zen.widget.linux.transparency" = true;
              # Unfocused windows otherwise get an opaque InactiveCaption background over the blur
              "zen.view.grey-out-inactive-windows" = false;
            };
            # Zen's default dark background (#131313) at niri's 0.85 terminal opacity, instead of
            # the 0.4 black it uses when transparency is on. Zen sets these inline on the
            # background elements from the workspace theme, so this overrides any theme picked in
            # the browser.
            userChrome = ''
              .zen-browser-generic-background {
                --zen-main-browser-background: rgb(19 19 19 / 0.85) !important;
                --zen-main-browser-background-old: rgb(19 19 19 / 0.85) !important;
                --zen-main-browser-background-toolbar: rgb(19 19 19 / 0.85) !important;
                --zen-main-browser-background-toolbar-old: rgb(19 19 19 / 0.85) !important;
              }
            '';
            # Only applied when Zen is closed during activation, and resets these tabs to their url
            pins = {
              "Command Center" = {
                url = "http://${eclypsecloud.hostname}:${toString eclypsecloud.homepagePort}";
                isEssential = true;
                position = 1;
              };
              "YouTube" = {
                url = "https://www.youtube.com";
                isEssential = true;
                position = 2;
              };
            };
            extensions = {
              force = true;
              settings = {
                "uBlock0@raymondhill.net".settings = {
                  selectedFilterLists = [
                    "ublock-filters"
                    "ublock-badware"
                    "ublock-privacy"
                    "ublock-unbreak"
                    "ublock-quick-fixes"
                  ];
                };
              };
            };
            search = {
              force = true;
              default = "google";
              engines =
                let
                  nixSnowflakeIcon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                in
                {
                  nix-packages = {
                    name = "Nix Packages";
                    urls = [
                      {
                        template = "https://search.nixos.org/packages";
                        params = [
                          {
                            name = "channel";
                            value = "unstable";
                          }
                          {
                            name = "query";
                            value = "{searchTerms}";
                          }
                        ];
                      }
                    ];
                    icon = nixSnowflakeIcon;
                    definedAliases = [ "@np" ];
                  };
                  nix-options = {
                    name = "Nix Options";
                    urls = [
                      {
                        template = "https://search.nixos.org/options";
                        params = [
                          {
                            name = "channel";
                            value = "unstable";
                          }
                          {
                            name = "query";
                            value = "{searchTerms}";
                          }
                        ];
                      }
                    ];
                    icon = nixSnowflakeIcon;
                    definedAliases = [ "@no" ];
                  };
                  home-manager = {
                    name = "Home Manager";
                    urls = [
                      {
                        template = "https://home-manager-options.extranix.com";
                        params = [
                          {
                            name = "query";
                            value = "{searchTerms}";
                          }
                        ];
                      }
                    ];
                    icon = nixSnowflakeIcon;
                    definedAliases = [ "@hm" ];
                  };
                  surugaya = {
                    name = "Surugaya";
                    urls = [
                      {
                        template = "https://www.suruga-ya.jp/search?search_word={searchTerms}";
                      }
                    ];
                    iconMapObj."16" = "https://www.suruga-ya.jp/drupal/themes/surugaya/favicon.ico";
                    definedAliases = [ "@suru" ];
                  };
                };
            };
          };
        };
    };
}
