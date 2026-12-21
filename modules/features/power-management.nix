{
  flake.modules.nixos.power-management = {
    services = {
      upower.enable = true;

      system76-scheduler.settings.cfsProfiles.enable = true;

      tlp = {
        enable = true;
        settings = {
          CPU_BOOST_ON_AC = 1;
          CPU_BOOST_ON_BAT = 0;
          CPU_SCALING_GOVERNOR_ON_AC = "performance";
          CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
          PLATFORM_PROFILE_ON_AC = "performance";
          PLATFORM_PROFILE_ON_BAT = "balanced";
        };
      };

      # Disable GNOME's power management (conflicts with TLP)
      power-profiles-daemon.enable = false;
    };

    powerManagement = {
      enable = true;
      powertop.enable = true;
    };
  };
}
