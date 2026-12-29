# Secrets

Secrets are managed with [agenix](https://github.com/ryantm/agenix) and
[agenix-rekey](https://github.com/oddlama/agenix-rekey). Everything lives in
`secrets/`:

- `originals/*.age` are the originals, encrypted to the age identity on every
  YubiKey, so any one of them can decrypt them.
- `master-identities/<name>.pub` are the YubiKeys' identity files. They hold
  nothing secret, only which YubiKey and slot to use. Every file in the folder
  is a master identity.
- `host-keys/<hostName>.pub` are the public halves of the hosts' own age keys. A
  host's key is generated right before it's installed, lives at
  `/var/lib/agenix/host.key`, and only ever exists on that host.
- `rekeyed/<hostName>/` are each host's secrets, re-encrypted to its key by
  `agenix rekey -a`, which also stages them in git. Run it whenever a secret or
  a host key changes. It needs a YubiKey.

Every key is post-quantum. The YubiKeys' identities are age-plugin-yubikey's
hybrid `tagpq` type (ML-KEM-768 + P-256), and since age 1.4, `age-keygen` makes
hybrid host keys (ML-KEM-768 + X25519).

The commands run from the repo root inside `nix develop`, which provides
`agenix` and `age`. It also sets `AGE_PQC_REQUIRED=YES`, so they refuse to
encrypt anything to a classic key.

## Adding or removing a YubiKey

Add or delete its file in `master-identities/`, then re-encrypt the originals to
the new set, with a YubiKey that can already decrypt them plugged in:

```sh
git add -A secrets/master-identities
agenix update-masterkeys
agenix rekey -a # the hosts' copies are named after a hash of the originals
```

When adding one, check that it can decrypt them on its own:

```sh
age -d -i secrets/master-identities/<name>.pub secrets/originals/<secret>.age > /dev/null && echo ok
```

agenix-rekey tries the identities in alphabetical order. Decrypting with a
YubiKey whose name sorts after one that isn't plugged in, it asks for the
missing one first: skip it, or set `AGENIX_REKEY_PRIMARY_IDENTITY` to the
plugged-in one's recipient, the `Recipient:` line in its identity file.
