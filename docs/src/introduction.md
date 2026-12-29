# Introduction

These are the docs for my NixOS configuration: how hosts are installed, how
secrets reach them, and how the YubiKeys that hold the keys to everything are
set up and replaced.

The configuration follows the
[dendritic pattern](https://github.com/mightyiam/dendritic): every file under
`modules/` is a flake-parts module, and each host is assembled from the features
it imports.

Hosts are meant to be cheap to wipe and rebuild. A host is fully described by
this repo, and its secrets are re-encrypted to it from the originals in
`secrets/`. What has to be kept safe are the YubiKeys, which hold the keys to
those originals, to SSH and to the encrypted disks, so there are always at least
two.

## Building these docs

Inside `nix develop`, `mdbook serve docs --open` serves them locally and
rebuilds on every edit. `nix build .#docs` renders them to `result/`.
