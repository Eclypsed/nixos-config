{
  inputs,
  ...
}:
{
  # Home Manager as a NixOS module. User modules that configure `home-manager.users.<name>` import
  # this, so a host with no such users doesn't get Home Manager at all.
  flake.modules.nixos.home-manager = {
    imports = [
      inputs.home-manager.nixosModules.home-manager
    ];

    home-manager = {
      useUserPackages = true;
      useGlobalPkgs = true;
      backupFileExtension = "backup";
    };
  };
}
