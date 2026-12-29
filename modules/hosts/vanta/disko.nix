{
  inputs,
  ...
}:
{
  flake.modules.nixos.vanta = {
    # disko derives fileSystems and swapDevices from this layout, and nixos-anywhere uses it to
    # partition and format the disk when installing (see docs/src/hosts/installing.md)
    imports = [ inputs.disko.nixosModules.disko ];

    # The layout vanta was first installed with (the NixOS manual's UEFI example). disko mounts
    # partitions by their GPT label, so the labels must match the disk vanta is running from.
    # When vanta is reinstalled, it switches to onyx's layout (see the README's TODO).
    disko.devices.disk.main = {
      type = "disk";
      device = "/dev/nvme0n1";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            label = "ESP";
            priority = 1;
            type = "EF00";
            size = "512M";
            content = {
              type = "filesystem";
              format = "vfat";
              extraArgs = [
                "-F"
                "32"
                "-n"
                "boot"
              ];
              mountpoint = "/boot";
              mountOptions = [
                "fmask=0077"
                "dmask=0077"
              ];
            };
          };
          root = {
            label = "root";
            end = "-8G";
            content = {
              type = "filesystem";
              format = "ext4";
              extraArgs = [
                "-L"
                "nixos"
              ];
              mountpoint = "/";
            };
          };
          swap = {
            label = "swap";
            size = "100%";
            content = {
              type = "swap";
              extraArgs = [
                "-L"
                "swap"
              ];
            };
          };
        };
      };
    };
  };
}
