{
  flake.modules.homeManager.image-viewer =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.qimgv ];

      xdg.mimeApps.defaultApplications."image/svg+xml" = [ "qimgv.desktop" ];
    };
}
