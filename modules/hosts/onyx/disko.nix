{
  inputs,
  ...
}:
{
  flake.modules.nixos.onyx =
    let
      # compress is filesystem-wide (the first subvolume mounted sets it); noatime is per mount. The
      # swap subvolume needs neither: swapfile I/O bypasses atime, and mkswapfile disables compression.
      # space_cache=v2, ssd and discard=async are already defaults.
      mountOptions = [
        "compress=zstd"
        "noatime"
      ];
    in
    {
      # disko derives fileSystems and swapDevices from this layout, and nixos-anywhere uses it to
      # partition and format the disk when installing (see docs/src/hosts/installing.md)
      imports = [ inputs.disko.nixosModules.disko ];

      disko.devices.disk.main = {
        type = "disk";
        # Check with `lsblk` in the installer. NVMe numbering isn't stable across boots once there's
        # a second NVMe drive; use its /dev/disk/by-id path then.
        device = "/dev/nvme0n1";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              priority = 1;
              type = "EF00";
              size = "1G";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [
                  "fmask=0077"
                  "dmask=0077"
                ];
              };
            };
            # Everything but the ESP is encrypted, swap included. Unlocks with either YubiKey (PIN, then
            # touch). It's formatted with a temporary passphrase, which is wiped once the YubiKeys
            # are enrolled (see docs/src/hosts/disk-encryption.md).
            root = {
              size = "100%";
              content = {
                type = "luks";
                name = "cryptroot";
                # Only read while installing: nixos-anywhere copies the passphrase here (see
                # docs/src/hosts/installing.md). Without it, disko asks for one twice instead.
                passwordFile = "/tmp/luks-passphrase";
                # settings go into boot.initrd.luks.devices, so they apply at every boot. (disko's
                # extraOpenArgs only apply when disko itself opens the disk while installing.)
                settings = {
                  # Pass TRIM through to the SSD. This reveals which blocks are unused, not their contents.
                  allowDiscards = true;
                  # Encrypt and decrypt right in the I/O path instead of queueing to dm-crypt's
                  # worker threads: lower latency on NVMe.
                  bypassWorkqueues = true;
                  # Wait for a YubiKey for as long as it takes: with the passphrase wiped, there's
                  # nothing to fall back to. Until a YubiKey is enrolled, it asks for the passphrase.
                  crypttabExtraOpts = [
                    "fido2-device=auto"
                    "token-timeout=0"
                  ];
                };
                content = {
                  type = "btrfs";
                  extraArgs = [
                    "-f"
                    "-L"
                    "nixos"
                  ];
                  # Separate subvolumes so / can be snapshotted or rolled back without touching home,
                  # the store, or the logs, and so the store is never included in snapshots.
                  subvolumes = {
                    "@root" = {
                      mountpoint = "/";
                      inherit mountOptions;
                    };
                    "@home" = {
                      mountpoint = "/home";
                      inherit mountOptions;
                    };
                    "@nix" = {
                      mountpoint = "/nix";
                      inherit mountOptions;
                    };
                    "@log" = {
                      mountpoint = "/var/log";
                      inherit mountOptions;
                    };
                    # A swapfile has to live outside any subvolume that gets snapshotted. disko makes
                    # it with `btrfs filesystem mkswapfile`, which also disables copy-on-write and
                    # compression.
                    "@swap" = {
                      mountpoint = "/.swapvol";
                      swap.swapfile.size = "8G";
                    };
                  };
                };
              };
            };
          };
        };
      };

      services.btrfs.autoScrub.enable = true;
    };
}
