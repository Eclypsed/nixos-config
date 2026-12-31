{
  flake.modules.nixos.onyx =
    { config, lib, ... }:
    let
      nvidia-smi = lib.getExe' config.hardware.nvidia.package.bin "nvidia-smi";
    in
    {
      # At idle the RTX 3050 drops to its lowest clocks and takes a few hundred milliseconds to ramp back
      # up, so the first niri animation after a pause stutters. Keep minimum clocks instead. Measured
      # idle power: 12.3 W with no floor, 12.7 W with the core floor, 21.4 W with both. The memory floor
      # also keeps PCIe at gen 4, and is what makes animations fully smooth.
      # Same idea as INTEL_GPU_MIN_FREQ_ON_AC on vanta.
      systemd.services.nvidia-clock-floor = {
        description = "Set minimum NVIDIA GPU clocks";
        wantedBy = [
          "multi-user.target"
          "suspend.target"
        ];
        after = [
          "nvidia-persistenced.service"
          "suspend.target" # Makes this run again on resume
        ];
        serviceConfig = {
          Type = "oneshot";
          # min,max in MHz. The max is the card's highest supported clock, so only the floor changes.
          ExecStart = [
            "${nvidia-smi} --lock-gpu-clocks=1200,2325"
            "${nvidia-smi} --lock-memory-clocks=5001,7001"
          ];
        };
      };

      # Clock locks are lost if the driver releases the GPU, so keep it initialized
      hardware.nvidia.nvidiaPersistenced = true;
    };
}
