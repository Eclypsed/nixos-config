{
  inputs,
  ...
}:
{
  # Declarative disk layouts: a host imports this and declares `disko.devices`. disko derives the
  # host's fileSystems and swapDevices from it, and nixos-anywhere uses it to partition and format
  # the disks when installing (see README).
  flake.modules.nixos.disko = {
    imports = [ inputs.disko.nixosModules.disko ];
  };

  perSystem =
    { pkgs, ... }:
    {
      devShellPackages = [ pkgs.nixos-anywhere ];
    };
}
