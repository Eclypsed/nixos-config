# Eclypse's Nix Config

My personal nixos configuration. Utilizes the dendritic pattern to manage my
devices:

- Vanta: Framework 13 (12th Gen Intel)
- Onyx: Desktop Workstation
- Umbra: Mackbook (2015) [TODO](README#TODO)
- Aether: Work machine WSL2

## Documentation

[`docs/`](docs/src/SUMMARY.md) is an
[mdBook](https://rust-lang.github.io/mdBook/) on installing hosts, disk
encryption, secrets and the YubiKeys. Inside `nix develop`,
`mdbook serve docs --open` serves it locally; `nix build .#docs` renders it to
`result/`.

## TODO

- [x] Onyx config
- [ ] Umbra config
  - [ ] Add nix-darwin support
- [x] disko
- [ ] Reinstall vanta with onyx's disk layout: 1G ESP, and LUKS (YubiKey-only
      unlock) holding btrfs subvolumes and a swapfile. Move
      `modules/hosts/onyx/disko.nix` into a shared feature then, with the device
      and swap size set per host.
- [x] Move vanta and aether to their own age keys
- [x] Post-quantum master identities (age-plugin-yubikey's `tagpq`), then rotate
      every secret
- [ ] Move alpha's age identity from PIV slot 83 to 82, where the classic one
      was. The key can't be moved (its ML-KEM seed is tied to the slot), so make
      a new one in 82 and re-encrypt with beta plugged in: see "Setting up a new
      YubiKey" (step 3) in `docs/src/keys/yubikeys.md` and "Adding or removing a
      YubiKey" in `docs/src/keys/secrets.md`. Then delete slot 83.
- [ ] impermanence OR preservation (persist `/var/lib/agenix/host.key`)
- [ ] Styling Updates
  - [ ] GTK
  - [ ] QT
  - [x] Icons
  - [ ] Move to neutral color scheme
- [ ] CachyOS Kernels?
- [ ] Add OMP
