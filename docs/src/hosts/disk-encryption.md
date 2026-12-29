# Disk encryption

Workstations encrypt everything but the ESP with LUKS, swap included, and unlock
it with a YubiKey: plug one in at boot, then give its FIDO2 PIN and a touch. Any
of the YubiKeys works, and nothing else does.

- **No passphrase or recovery key**, since either would be one more secret to
  store. Losing every YubiKey means reinstalling the host, which is cheap by
  design.
- **No TPM**, so the motherboard, CPU or firmware can change without
  re-enrolling anything. The cost is that a workstation can't boot unattended,
  which none of them need to. Servers will want TPM unlocking with Secure Boot
  instead.

## How it works

`systemd-cryptenroll` enrolls each YubiKey in a keyslot of its own. Nothing is
stored on the YubiKey: the LUKS header keeps a FIDO2 credential ID, and the
YubiKey turns it into the slot's key with a secret that never leaves it. So a
YubiKey can be enrolled on any number of disks.

The host's disko layout sets the unlock options, `fido2-device=auto` and
`token-timeout=0`: boot waits for a YubiKey for as long as it takes. Until one
is enrolled, it asks for the passphrase instead.

disko formats the disk with a temporary passphrase, because the YubiKeys can
only be enrolled once the host is running. It's wiped after enrolling, but it's
random anyway: an SSD can keep an old copy of a wiped keyslot in its spare
flash.

## Enrolling the YubiKeys

Step 4 of [installing a host](installing.md). With every YubiKey at hand, on the
new machine, for each one plugged in alone:

```sh
disk=/dev/disk/by-partlabel/disk-main-root # the LUKS partition in the host's disko layout
sudo systemd-cryptenroll --fido2-device=auto "$disk"
```

It asks for the passphrase, the YubiKey's FIDO2 PIN, then a touch.

Reboot and unlock with a YubiKey to check that it works, then wipe the
passphrase and delete `"$luks"` on the machine you installed from:

```sh
sudo systemd-cryptenroll "$disk" # lists the keyslots: one password, one fido2 per YubiKey
sudo systemd-cryptenroll --wipe-slot=password "$disk"
```

## Adding or replacing a YubiKey

There's no passphrase, so an enrolled YubiKey unlocks the disk for the new one's
enrollment. On each encrypted host, with an enrolled YubiKey and the new one
plugged in:

```sh
disk=/dev/disk/by-partlabel/disk-main-root
sudo systemd-cryptenroll --fido2-device=list # plug the enrolled one in first to tell them apart
old=/dev/hidrawN new=/dev/hidrawM
sudo systemd-cryptenroll --unlock-fido2-device="$old" --fido2-device="$new" "$disk"
```

To replace a lost or broken YubiKey, its keyslot has to go too, but the listing
shows every YubiKey as just `fido2`, so there's no telling which slot is its.
Instead, enroll the new one while wiping every other FIDO2 slot, then enroll the
remaining ones again:

```sh
sudo systemd-cryptenroll --unlock-fido2-device="$old" --fido2-device="$new" --wipe-slot=fido2 "$disk"
sudo systemd-cryptenroll --unlock-fido2-device="$new" --fido2-device="$old" "$disk"
```

With more than two YubiKeys, repeat the last command for each one still in use.
