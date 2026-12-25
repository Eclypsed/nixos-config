{
  flake.modules.nixos.power-management = {
    services = {
      upower.enable = true;

      tlp = {
        enable = true;

        # tlp-pd serves TLP's profiles over the power-profiles-daemon D-Bus API, so noctalia and
        # tlpctl can switch them. TLP starts in performance on AC or on a machine without a battery,
        # and balanced on battery; a profile picked by hand holds until reboot.
        pd.enable = true;

        # Profile-split settings: _AC is performance, _BAT is balanced, _SAV is power-saver (falling
        # back to _BAT). When setting one, give every profile a value: an unset one leaves the previous
        # profile's in place.
        # Battery thresholds and other hardware tuning belong in the host.
        settings = {
          CPU_BOOST_ON_AC = 1;
          CPU_BOOST_ON_BAT = 1;
          CPU_BOOST_ON_SAV = 0;
        };
      };

      # tlp-pd owns the same D-Bus names. Also overrides noctalia's recommendedServices default.
      power-profiles-daemon.enable = false;
    };
  };
}
