{
  inputs,
  self,
  ...
}:
{
  # Home Manager as a NixOS module. User modules that configure `home-manager.users.<name>` import
  # this, so a host with no such users doesn't get Home Manager at all.
  flake.modules.nixos.home-manager =
    { config, ... }:
    {
      imports = [
        inputs.home-manager.nixosModules.home-manager
      ];

      home-manager = {
        useUserPackages = true;
        useGlobalPkgs = true;
        backupFileExtension = "backup";

        # Every user gets the system's constants (from system-base), host overrides included
        sharedModules = [
          {
            imports = [ self.modules.generic.constants ];
            inherit (config) constants;
          }
        ];
      };
    };
}
