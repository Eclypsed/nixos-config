{
  # Installing hosts remotely (see README). Hosts that nixos-anywhere partitions import disko's NixOS
  # module and declare their disks in their own disko.nix.
  perSystem =
    { pkgs, ... }:
    {
      devShellPackages = [ pkgs.nixos-anywhere ];
    };
}
