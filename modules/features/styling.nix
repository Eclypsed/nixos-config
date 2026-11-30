{
  flake.modules.homeManager.styling =
    {
      # config,
      pkgs,
      ...
    }:
    {
      home = {
        pointerCursor = {
          enable = true;
          name = "catppuccin-mocha-dark-cursors";
          package = pkgs.catppuccin-cursors.mochaDark;
          size = 16;
          x11.enable = true;
          gtk.enable = true;
        };
      };

      # TODO: Icon styling gaps
      # - Qt apps don't get Colloid since qt is disabled (see the commented out qt config below)
      # - Colloid follows the color scheme (FollowsColorScheme=true), but only apps that recolor
      #   icons from a palette like luciole do. Other GTK apps show stock blue Colloid instead of
      #   the noctalia palette. The catppuccin scheme variant would be a closer static match:
      #   pkgs.colloid-icon-theme.override { schemeVariants = [ "catppuccin" ]; }
      gtk = {
        enable = true;
        colorScheme = "dark";
        iconTheme = {
          name = "Colloid-Dark";
          package = pkgs.colloid-icon-theme;
        };
        # Nothing uses GTK 2, and an unmanaged ~/.gtkrc-2.0 and its backup already exist
        gtk2.enable = false;
      };

      #   gtk = {
      #     enable = true;
      #     colorScheme = "dark";
      #     iconTheme = {
      #       name = "MoreWaita";
      #       package = pkgs.morewaita-icon-theme;
      #     };
      #     theme = {
      #       name = "adw-gtk3-dark";
      #       package = pkgs.adw-gtk3;
      #     };
      #     gtk4.theme = config.gtk.theme;
      #   };

      #   qt =
      #     let
      #       qt_settings = ver: {
      #         Appearance = {
      #           color_scheme_path = "${config.xdg.configHome}/${ver}/colors/noctalia.conf";
      #           custom_palette = true;
      #           icon_theme = "MoreWaita";
      #           standard_dialogs = "xdgdesktopportal";
      #           style = "Breeze";
      #         };
      #         Fonts = {
      #           fixed = "\"${builtins.head config.fonts.fontconfig.defaultFonts.monospace},12\"";
      #           general = "\"${builtins.head config.fonts.fontconfig.defaultFonts.sansSerif},12\"";
      #         };
      #       };
      #     in
      #     {
      #       enable = true;
      #       platformTheme.name = "qtct";
      #       style.name = "breeze";
      #       qt5ctSettings = qt_settings "qt5ct";
      #       qt6ctSettings = qt_settings "qt6ct";
      #     };

      #   home.sessionVariables = {
      #     QS_ICON_THEME = "MoreWaita";
      #   };
    };
}
