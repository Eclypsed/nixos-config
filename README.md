# Eclypse's Nix Config

My personal nixos configuration. Utilizes the dendritic pattern to manage my devices:

- Vanta: Framework 13 (12th Gen Intel)
- Onyx: Desktop Workstation [TODO](README#TODO)
- Umbra: Mackbook (2015) [TODO](README#TODO)
- Aether: Work machine WSL2

## Secrets

Secrets are managed with [agenix](https://github.com/ryantm/agenix) and
[agenix-rekey](https://github.com/oddlama/agenix-rekey):

- `secrets/*.age` are the originals, encrypted to the master identity on my YubiKey
  (`secrets/age-yubikey-identity-d9ed335b.pub`).
- Every host has its own age key at `/var/lib/agenix/host.key`. It is generated right before the
  host is installed and only ever exists on that host. Its public half is
  `secrets/host-keys/<hostName>.pub`.
- `agenix rekey -a` re-encrypts the secrets each host uses to that host's key, into
  `secrets/rekeyed/<hostName>/`, and stages the results in git. Run it whenever a secret or a host
  key changes. It needs the YubiKey.

Host keys are post-quantum: since age 1.4, `age-keygen` makes hybrid ML-KEM-768 + X25519 keys. The
originals are still encrypted to the YubiKey's classic P-256 key.

The commands below run from the repo root inside `nix develop`, which provides `agenix`,
`age-keygen` and `nixos-anywhere`.

## Installing NixOS on a machine

[nixos-anywhere](https://github.com/nix-community/nixos-anywhere) partitions the machine's disks
following the host's [disko](https://github.com/nix-community/disko) layout, installs the host's
configuration and copies its key onto it, all over SSH. **This erases the disks in the layout.**

You need:

- A host configuration in `modules/hosts/<host>/` with `networking.hostName = "<host>"`, which
  imports disko's NixOS module and declares `disko.devices` (see `modules/hosts/vanta/disko.nix`).
- The machine booted into the [NixOS installer](https://nixos.org/download/#nixos-iso). On its
  console, run `sudo passwd` to set a root password for SSH, and `ip addr` for its address.
- The YubiKey, for `agenix rekey`.

1. **New hardware only:** detect the machine's hardware (kernel modules, CPU microcode). This
   leaves the disks alone.

   ```sh
   nixos-anywhere --flake .#<host> --target-host root@<ip> --phases kexec \
     --generate-hardware-config nixos-generate-config modules/hosts/<host>/_hardware-configuration.nix
   ```

   Then add `imports = [ ./_hardware-configuration.nix ];` to `flake.modules.nixos.<host>`. The
   file is a plain NixOS module, and the leading `_` keeps import-tree from loading it as a
   flake-parts module, so it can be regenerated without hand edits. If
   [nixos-hardware](https://github.com/NixOS/nixos-hardware) has a module for the machine, import
   that too.

2. Generate the host's key and encrypt its secrets to it:

   ```sh
   host=<host>
   stage=$(mktemp -d)
   install -d -m 755 "$stage/var" "$stage/var/lib"
   install -d -m 700 "$stage/var/lib/agenix"
   age-keygen -o "$stage/var/lib/agenix/host.key"
   age-keygen -y "$stage/var/lib/agenix/host.key" > "secrets/host-keys/$host.pub"
   git add "secrets/host-keys/$host.pub"
   agenix rekey -a
   ```

3. Install, copying the key onto the new system, then delete the local copy:

   ```sh
   nixos-anywhere --flake ".#$host" --target-host root@<ip> --extra-files "$stage"
   rm -rf "$stage"
   ```

   The machine reboots into its new system with its secrets in place. Commit the changes under
   `secrets/` (and `_hardware-configuration.nix`).

Reinstalling a host is the same, minus step 1: step 2 gives it a new key, so its old key stops
working. To reinstall vanta, run nixos-anywhere from another machine; if only vanta can use the
YubiKey, run `agenix rekey -a` there before wiping it.

## Moving vanta and aether to their own keys

vanta and aether were installed before hosts had their own age key: their `.pub` files still hold
their SSH host key, and they decrypt with `/etc/ssh/ssh_host_ed25519_key`. To move one over, run
this on that host:

```sh
sudo install -d -m 700 /var/lib/agenix
age-keygen | sudo install -m 600 /dev/stdin /var/lib/agenix/host.key
sudo cat /var/lib/agenix/host.key | age-keygen -y > "secrets/host-keys/$(hostname).pub"
```

Then run `agenix rekey -a` on vanta, commit, and rebuild the host. For aether: commit and push its
`.pub`, rekey on vanta and push, then pull and rebuild on aether. The key must be in place before
the host rebuilds with its new `.pub`, or it can't decrypt its secrets (including its user's
password).

Once both are moved, delete `usesSshHostKey` from `modules/nix/tools/secrets.nix` and this section.

## TODO

- [ ] Onyx config
- [ ] Umbra config
  - [ ] Add nix-darwin support
- [x] disko
- [ ] Move vanta and aether to their own age keys
- [ ] Post-quantum master identity, once agenix-rekey supports age-plugin-yubikey's `age1tagpq1`
      recipients (or a post-quantum YubiKey), then rotate every secret
- [ ] impermanence OR preservation (persist `/var/lib/agenix/host.key`)
- [ ] Styling Updates
  - [ ] GTK
  - [ ] QT
  - [x] Icons
  - [ ] Move to neutral color scheme
