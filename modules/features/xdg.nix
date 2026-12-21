{
  flake.modules.homeManager.xdg =
    {
      config,
      ...
    }:
    {
      xdg = {
        enable = true;
        userDirs = {
          enable = true;
          setSessionVariables = true;
          createDirectories = true;
          extraConfig = {
            SCREENSHOTS = "${config.xdg.userDirs.pictures}/Screenshots";
            WALLPAPERS = "${config.xdg.userDirs.pictures}/Wallpapers";
          };
        };
        mimeApps = {
          enable = true;
          # Each feature sets xdg.mimeApps.defaultApplications for the app it installs. Every one of
          # those defaults is also re-advertised here: nixpkgs' wrapFirefox regenerates the zen
          # .desktop file with a fixed mime list (html, xml, xhtml+xml, xul+xml, http, https) that
          # strips pdf/json/xpinstall from upstream zen-browser-flake, and the qimgv and helix
          # desktop files also don't declare the extra types we map. gio refuses to treat an app as
          # a valid handler for a mime type it doesn't advertise, so the GNOME portal shows
          # "No Apps Available" even when defaultApplications is set. Re-advertising via
          # associations.added fixes the lookup without patching each .desktop file.
          associations.added = config.xdg.mimeApps.defaultApplications;
        };
      };
    };
}
