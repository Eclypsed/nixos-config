{
  flake.modules.nixos.intel =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      services.thermald.enable = true;

      # With Plymouth, load the GPU driver in the initrd so the splash shows there, the disk unlock
      # prompt included. Without it, leave the driver for later: loading it early garbles the text
      # unlock prompt (NixOS/nixos-hardware#903), which is why nixos-hardware's Framework 12th-gen
      # module stopped doing it.
      boot.initrd.kernelModules = lib.mkIf config.boot.plymouth.enable [ "i915" ];

      hardware.graphics = {
        enable = true;
        extraPackages = with pkgs; [
          intel-media-driver
          intel-ocl
          intel-vaapi-driver
          vpl-gpu-rt
          libvdpau-va-gl
          libva-vdpau-driver
        ];
      };
    };
}
