# Installing a host

[nixos-anywhere](https://github.com/nix-community/nixos-anywhere) partitions the
machine's disks following the host's
[disko](https://github.com/nix-community/disko) layout, installs the host's
configuration and copies its key onto it, all over SSH.
**This erases the disks in the layout.**

The commands run from the repo root inside `nix develop`, which provides
`agenix`, `age-keygen` and `nixos-anywhere`.

You need:

- A host configuration in `modules/hosts/<host>/` with
  `networking.hostName = "<host>"`, which imports disko's NixOS module and
  declares `disko.devices` (see the other hosts' `disko.nix`).
- The machine booted into the
  [NixOS installer](https://nixos.org/download/#nixos-iso). On its console, run
  `sudo passwd` to set a root password for SSH, and `ip addr` for its address.
- A YubiKey, for `agenix rekey`. For a host with an encrypted disk, all of them:
  each one gets enrolled to unlock it.

## 1. Detect the hardware

New hardware only: detect the machine's hardware (kernel modules, CPU
microcode). This leaves the disks alone.

```sh
nixos-anywhere --flake .#<host> --target-host root@<ip> --phases kexec \
  --generate-hardware-config nixos-generate-config modules/hosts/<host>/_hardware-configuration.nix
```

Then add `imports = [ ./_hardware-configuration.nix ];` to
`flake.modules.nixos.<host>`. The file is a plain NixOS module, and the leading
`_` keeps import-tree from loading it as a flake-parts module, so it can be
regenerated without hand edits. If
[nixos-hardware](https://github.com/NixOS/nixos-hardware) has a module for the
machine, import that too.

## 2. Generate the host's key

Generate the host's age key and encrypt its secrets to it (see
[Secrets](../keys/secrets.md)):

```sh
host=<host>
stage=$(mktemp -d -p "$XDG_RUNTIME_DIR") # a tmpfs, so the key never touches this machine's disk
install -d -m 755 "$stage/var" "$stage/var/lib"
install -d -m 700 "$stage/var/lib/agenix"
age-keygen -o "$stage/var/lib/agenix/host.key"
age-keygen -y "$stage/var/lib/agenix/host.key" > "secrets/host-keys/$host.pub"
git add "secrets/host-keys/$host.pub"
agenix rekey -a
```

## 3. Install

Install, copying the key onto the new system, then delete the local copy:

```sh
nixos-anywhere --flake ".#$host" --target-host root@<ip> --extra-files "$stage"
rm -rf "$stage"
```

For a host with an encrypted disk, disko formats it with a temporary passphrase,
read from `/tmp/luks-passphrase` on the installer. Generate one and pass it
along instead:

```sh
luks=$(mktemp -p "$XDG_RUNTIME_DIR")
nix run nixpkgs#xkcdpass -- -n 6 > "$luks"
cat "$luks" # you type this to unlock the first boot
nixos-anywhere --flake ".#$host" --target-host root@<ip> --extra-files "$stage" \
  --disk-encryption-keys /tmp/luks-passphrase "$luks"
rm -rf "$stage" # keep "$luks" until step 4 is done
```

The machine reboots into its new system with its secrets in place. Commit the
changes under `secrets/` (and `_hardware-configuration.nix`).

## 4. Enroll the YubiKeys

Encrypted disks only: enroll every YubiKey to unlock the disk, then wipe the
temporary passphrase. See
[Enrolling the YubiKeys](disk-encryption.md#enrolling-the-yubikeys).

## Reinstalling

Reinstalling a host is the same, minus step 1: step 2 gives it a new key, so its
old key stops working. To reinstall the machine you'd normally run these
commands from, run nixos-anywhere from another one, and if the old one is the
only machine that can use the YubiKeys, run `agenix rekey -a` there before
wiping it.
