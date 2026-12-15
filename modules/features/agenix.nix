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
      lib,
      ...
    }:
    {
      imports = [
        inputs.agenix.nixosModules.default
        inputs.agenix-rekey.nixosModules.default
      ];

      # On second thought, at some point it would be nice to be able to remove this option.
      # Host public age key. Should be provisioned on dev machine, sending the private key to the target host before deployment.
      options.hostPubkey = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "The public key of the host. Will be null until generated on first rebuild";
      };

      config.age = {
        # Need to explicitly set identity paths in case OpenSSH daemon is disabled
        # but the host keys are still generated via services.openssh.generateHostKeys = true
        identityPaths = map (key: key.path) (
          builtins.filter (
            key:
            builtins.elem key.type [
              "ed25519"
              "rsa"
            ]
          ) config.services.openssh.hostKeys
        );
        rekey = {
          masterIdentities = [ "${self}/secrets/age-yubikey-identity-d9ed335b.pub" ];
          storageMode = "local";
          localStorageDir = "${self}/secrets/rekeyed/${config.networking.hostName}";
        }
        # We only set the hostPubkey if one is supplied. For new hosts the pub key will not
        # exist until it is generated after the first rebuild. Runtime decryption will fail
        # but then the ssh host key will be generated in /etc/ssh and can be supplied
        // lib.optionalAttrs (config.hostPubkey != null) {
          hostPubkey = config.hostPubkey;
        };
      };
    };
}
