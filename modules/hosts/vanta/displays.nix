{
  flake.modules.nixos.vanta = {
    # logind only treats the laptop as docked while an external display is connected *and* enabled.
    # When the TV goes into standby it drops hotplug, the dock's MST connector disappears, and with the
    # lid closed logind falls back to HandleLidSwitch and suspends. The MST re-probe on resume then
    # races niri, so the TV is never picked back up. Don't suspend on lid close while on AC power.
    services.logind.settings.Login.HandleLidSwitchExternalPower = "ignore";

    services.displayManager.noctalia-greeter.settings.output.refresh_rate =
      "LG Electronics LG TV SSCR2 0x01010101:120";

    home-manager.sharedModules = [
      {
        services.shikane = {
          enable = true;
          settings = {
            profile = [
              {
                name = "Laptop";
                output = [
                  {
                    search = "eDP-1";
                    enable = true;
                    scale = 1.0;
                  }
                ];
              }
              {
                name = "Docked";
                output = [
                  {
                    search = "eDP-1";
                    enable = false;
                    scale = 1.0;
                  }
                  {
                    search = [
                      "m=LG TV SSCR2"
                      "s=0x01010101"
                      "v=LG Electronics"
                    ];
                    enable = true;
                    scale = 1.0;
                    mode = {
                      width = 3840;
                      height = 2160;
                      refresh = 120;
                    };
                    position = "0,0";
                  }
                ];
              }
            ];
          };
        };
      }
    ];
  };
}
