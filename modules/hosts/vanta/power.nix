{
  flake.modules.nixos.vanta = {
    # logind only treats the laptop as docked while an external display is connected *and* enabled.
    # When the TV goes into standby it drops hotplug, the dock's MST connector disappears, and with the
    # lid closed logind falls back to HandleLidSwitch and suspends. The MST re-probe on resume then
    # races niri, so the TV is never picked back up. Don't suspend on lid close while on AC power.
    services.logind.settings.Login.HandleLidSwitchExternalPower = "ignore";

    # Hardware-specific TLP tuning, merged into the settings from the power-management feature
    services.tlp.settings = {
      START_CHARGE_THRESH_BAT1 = 65; # Only STOP_CHARGE_THRESH available on Framework
      STOP_CHARGE_THRESH_BAT1 = 80;
      # Fixes stuttering Hyprland animations on Intel iGPU (https://wiki.hypr.land/Configuring/Performance/)
      INTEL_GPU_MIN_FREQ_ON_AC = 500;
      INTEL_GPU_MIN_FREQ_ON_BAT = 500;
    };

    # The Logitech keyboard's receiver (046d:c547) signals a remote wakeup seconds into every
    # suspend, so the laptop would never stay asleep. The mouse receiver can still wake it.
    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="046d", ATTR{idProduct}=="c547", ATTR{power/wakeup}="disabled"
    '';
  };
}
