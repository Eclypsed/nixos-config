{
  inputs,
  ...
}:
{
  flake.modules.homeManager.firefox =
    {
      config,
      pkgs,
      ...
    }:
    let
      # NUR called directly with our pkgs: the same packages its overlay would provide, without
      # every host carrying the overlay just for these add-ons
      firefox-addons =
        (import inputs.nur {
          nurpkgs = pkgs;
          inherit pkgs;
        }).repos.rycee.firefox-addons;

      inherit (config.constants) eclypsecloud;
    in
    {
      imports = [
        inputs.textfox.homeManagerModules.default
      ];

      programs.firefox = {
        enable = true;
        configPath = ".mozilla/firefox"; # This is legacy, but sticking with it for now
        # configPath = "${config.xdg.configHome}/mozilla/firefox"; This doesn't work properly for some reason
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
          Homepage = {
            URL = "http://${eclypsecloud.hostname}:${toString eclypsecloud.homepagePort}";
            Locked = true;
            StartPage = "homepage";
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
        profiles.eclypse = {
          name = "Eclypse";
          isDefault = true;
          extensions = {
            force = true;
            # For a list of available packaged extensions, see:
            # https://github.com/nix-community/nur-combined/blob/main/repos/rycee/pkgs/firefox-addons/addons.json
            packages = with firefox-addons; [
              ublock-origin
              bitwarden
              firefox-color # TODO: Declarative Firefox colors
              enhancer-for-youtube
            ];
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
            default = "google";
            force = true;
            engines = {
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
                icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                definedAliases = [ "@np" ];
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
                icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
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
          settings = {
            # Auto-enable extensions
            "extensions.autoDisableScopes" = 0;
          };
        };
      };

      textfox = {
        enable = true;
        profiles = [ "eclypse" ];
        config = {
          background = {
            color = "#1e1e2e";
          };
          border = {
            color = "#313244";
            width = "2px";
            transition = "1.0s ease";
            radius = "5px";
          };
          displayWindowControls = false;
          displayNavButtons = false;
          displayUrlbarIcons = false;
          displaySidebarTools = true;
          displayTitles = false;
          font = {
            family = config.constants.fonts.monospace;
            size = "15px";
            accent = "#313244";
          };
          tabs = {
            horizontal.enable = true;
            vertical.enable = true;
          };
          navbar = {
            margin = "8px 8px 2px";
            padding = "4px";
          };
          bookmarks = {
            alignment = "left";
          };
          icons = {
            toolbar.extensions.enable = true;
            context.extensions.enable = true;
            context.firefox.enable = true;
          };
        };
      };
    };
}
