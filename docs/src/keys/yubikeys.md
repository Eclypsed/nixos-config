# YubiKeys

The YubiKeys hold the keys that can't be regenerated: the SSH key for logins and
commit signing, the age identity that decrypts the [secrets](secrets.md), and
what unlocks the [encrypted disks](../hosts/disk-encryption.md). Keys made on a
YubiKey can't be copied off it, so each YubiKey has its own of each, and
everything that trusts one YubiKey trusts all of them. There are always at least
two, and a lost or broken one is replaced right away.

## Names

YubiKeys are named in order: alpha, beta, gamma, and so on. A replacement gets
the next unused name. The name shows up in everything on the YubiKey:

| Key          | Named                                                         |
| ------------ | ------------------------------------------------------------- |
| SSH key      | application `ssh:<name>`, files `~/.ssh/id_ed25519_sk_rk_<name>` |
| age identity | `agenix-rekey-<name>`, file `secrets/master-identities/<name>.pub` |

## What's on a YubiKey

- **FIDO2:** the SSH key, which is stored on the YubiKey, and disk unlocking,
  which stores nothing on it. `ykman fido reset` erases the SSH key and voids
  the disk enrollments. It's the only way back after eight wrong PINs in a row.
- **PIV:** the age identity, a post-quantum hybrid of P-256 and ML-KEM-768. The
  P-256 key never leaves the YubiKey; the ML-KEM seed is stored next to it and
  can be read off with the PIN. `ykman piv reset` erases both. It's the only way
  back after three wrong PINs and then three wrong PUKs.

## Setting up a new YubiKey

Plug in only the new YubiKey while creating its keys, so no tool picks another
one.

1. Set its FIDO2 PIN with `ykman fido access change-pin`.

2. Create its SSH key:

   ```sh
   ssh-keygen -t ed25519-sk -O resident -O application=ssh:<name> -C ssh:<name> \
     -f ~/.ssh/id_ed25519_sk_rk_<name>
   ```

   The application can't be changed later. On another machine, `ssh-keygen -K`
   gets the files back off the YubiKey and names them after it.

3. Create its age identity with `age-plugin-yubikey`, which also replaces the
   default PIV PIN and PUK: type _tagpq_, any free slot, named
   `agenix-rekey-<name>`, PIN policy _once_, touch policy _always_. It has to be
   _tagpq_: age won't encrypt a file to both post-quantum and classic
   recipients. Save the identity file as `secrets/master-identities/<name>.pub`
   and [re-encrypt the secrets](secrets.md#adding-or-removing-a-yubikey).

4. Add its SSH public key wherever the others are trusted, this repo's git and
   SSH settings included.

5. [Enroll it on the encrypted disks](../hosts/disk-encryption.md#adding-or-replacing-a-yubikey).

## Replacing a lost or broken YubiKey

Set up a new one, then remove the old one everywhere: its SSH key, its identity
file (then re-encrypt the secrets), and its disk enrollments, which the disk
steps for replacing a YubiKey take care of. If it was stolen and its PIV PIN
might be known, also rotate the secrets: their history in git is still encrypted
to it.
