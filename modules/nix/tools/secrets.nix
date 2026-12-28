{
  self,
  inputs,
  ...
}:
let
  # Each host decrypts its secrets with its own age key, which exists only on that host. The
  # install steps (docs/src/hosts/installing.md) generate it, copy it onto the machine, and put its
  # public half in secrets/host-keys/<hostName>.pub, which is what agenix-rekey encrypts the host's
  # secrets to.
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

      # Every master identity and host key is post-quantum. With this set, age and rage (which
      # agenix runs) refuse to encrypt anything to a classic key.
      devShellEnv.AGE_PQC_REQUIRED = "YES";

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

      # Every YubiKey's split identity, so any of them can decrypt the originals in
      # secrets/originals/. agenix-rekey tries them in order, which is alphabetical here.
      masterIdentitiesDir = "${self}/secrets/master-identities";
      # agenix-rekey only finds the `age1yubikey1` recipients that age-plugin-yubikey 0.5 wrote in
      # identity files, not the `age1tagpq1` ones 0.6 writes, so pass each file's recipient along.
      recipientOf =
        file:
        let
          recipients =
            builtins.readFile file
            |> lib.splitString "\n"
            |> map (builtins.match "#[[:space:]]*Recipient:[[:space:]]*(age1[0-9a-z]+)[[:space:]]*")
            |> lib.filter (match: match != null);
        in
        if lib.length recipients == 1 then
          lib.head (lib.head recipients)
        else
          throw "${file} should have exactly one `# Recipient: age1...` line";
      masterIdentities =
        builtins.readDir masterIdentitiesDir
        |> lib.filterAttrs (name: type: type == "regular" && lib.hasSuffix ".pub" name)
        |> lib.attrNames
        |> map (
          name:
          let
            identity = "${masterIdentitiesDir}/${name}";
          in
          {
            inherit identity;
            pubkey = recipientOf identity;
          }
        );
    in
    {
      imports = [
        inputs.agenix.nixosModules.default
        inputs.agenix-rekey.nixosModules.default
      ];

      age = {
        identityPaths = [ hostKeyPath ];
        rekey = {
          # Without a .pub file agenix-rekey falls back to a placeholder key and warns: the system
          # still builds, but none of its secrets can be decrypted.
          hostPubkey = lib.mkIf hasPubkey pubkey;
          inherit masterIdentities;
          storageMode = "local";
          localStorageDir = "${self}/secrets/rekeyed/${config.networking.hostName}";
        };
      };
    };
}
