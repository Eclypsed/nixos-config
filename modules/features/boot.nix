{
  inputs,
  ...
}:
{
  flake.modules.nixos.boot =
    { pkgs, ... }:
    {
      boot = {
        loader = {
          systemd-boot = {
            enable = true;
            configurationLimit = 10;
          };
          efi.canTouchEfiVariables = true;
        };

        # A macOS-style boot splash: the NixOS logo over a progress bar. It shows the disk unlock
        # prompt too. Esc switches to the boot messages and back.
        plymouth = {
          enable = true;
          theme = "mac-style";
          themePackages = [
            inputs.mac-style-plymouth.packages.${pkgs.stdenv.hostPlatform.system}.default
          ];
        };

        # Keep kernel and udev messages off the screen before the splash appears. Errors still show.
        consoleLogLevel = 3;
        kernelParams = [
          "quiet"
          "udev.log_level=3"
        ];
      };
    };
}
