{
  self,
  inputs,
  ...
}:
{
  imports = [
    inputs.agenix-rekey.flakeModule
  ];

  perSystem =
    { config, pkgs, ... }:
    {
      devShells.default = pkgs.mkShell {
        packages = [ config.agenix-rekey.package ];
      };

      agenix-rekey.nixosConfigurations = inputs.self.nixosConfigurations;
    };

  flake.modules.nixos.agenix =
    {
      config,
      ...
    }:
    {
      imports = [
        inputs.agenix.nixosModules.default
        inputs.agenix-rekey.nixosModules.default
      ];

      services.openssh.generateHostKeys = true;

      age =
        let
          valid_key_types = [
            "ed25519"
            "rsa"
          ];
          is_valid_key = key: builtins.elem key.type valid_key_types;
        in
        {
          # Need to explicitly set identity paths in case OpenSSH daemon is disabled
          # but the host keys are still generated via services.openssh.generateHostKeys = true
          identityPaths =
            config.services.openssh.hostKeys |> builtins.filter is_valid_key |> map (key: key.path);
          rekey = {
            masterIdentities = [ "${self}/secrets/age-yubikey-identity-d9ed335b.pub" ];
            storageMode = "local";
            localStorageDir = "${self}/secrets/rekeyed/${config.networking.hostName}";
          };
        };
    };
}
