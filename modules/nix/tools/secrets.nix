{
  self,
  inputs,
  ...
}:
let
  # Each host decrypts its secrets with its own age key, which exists only on that host. The
  # README's install steps generate it, copy it onto the machine, and put its public half in
  # secrets/host-keys/<hostName>.pub, which is what agenix-rekey encrypts the host's secrets to.
  hostKeyPath = "/var/lib/agenix/host.key";
in
{
  imports = [
    inputs.agenix-rekey.flakeModule
  ];

  perSystem =
    { config, pkgs, ... }:
    {
      devShellPackages = [
        config.agenix-rekey.package
        pkgs.age # age-keygen, for host keys
      ];

      agenix-rekey.nixosConfigurations = inputs.self.nixosConfigurations;
    };

  flake.modules.nixos.secrets =
    {
      config,
      lib,
      ...
    }:
    let
      pubkeyFile = "${self}/secrets/host-keys/${config.networking.hostName}.pub";
      hasPubkey = builtins.pathExists pubkeyFile;
      # "<type> <key> [comment]" -> "<type> <key>": the rekeyed file names hash this exact string
      pubkey =
        builtins.readFile pubkeyFile
        |> lib.trim
        |> lib.splitString " "
        |> lib.take 2
        |> lib.concatStringsSep " ";

      # Transitional: hosts installed before they had their own age key still have their SSH host
      # key in their .pub file and decrypt with it. Remove once every host is migrated (README).
      usesSshHostKey = hasPubkey && lib.hasPrefix "ssh-ed25519 " pubkey;
    in
    {
      imports = [
        inputs.agenix.nixosModules.default
        inputs.agenix-rekey.nixosModules.default
      ];

      age = {
        identityPaths = if usesSshHostKey then [ "/etc/ssh/ssh_host_ed25519_key" ] else [ hostKeyPath ];
        rekey = {
          # Without a .pub file agenix-rekey falls back to a placeholder key and warns: the system
          # still builds, but none of its secrets can be decrypted.
          hostPubkey = lib.mkIf hasPubkey pubkey;
          masterIdentities = [ "${self}/secrets/age-yubikey-identity-d9ed335b.pub" ];
          storageMode = "local";
          localStorageDir = "${self}/secrets/rekeyed/${config.networking.hostName}";
        };
      };
    };
}
