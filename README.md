# Ubuntu Touch on moto g34 5G (fogos)

Experimental, unofficial port: Ubuntu Touch 24.04-2.x, Halium 16, LineageOS 23.2 (Android 16)
kernel and vendor. **Flashing erases the phone and can leave it unbootable. Back up first.**

## Status
| Works | Not working | Untested |
|---|---|---|
| Boot, display (120 Hz mode) | Docker (kernel options missing) | Fingerprint enrolment and unlock |
| 5G mobile data through NetworkManager, reconnects after boot | IPv6 over mobile data | Reading NFC tags, Bluetooth pairing |
| Auto-rotate, AppArmor | USB tethering (not set up) | Wi-Fi, audio, camera, GPS |
| Fingerprint service, NFC adapter, Bluetooth powers on | | Calls, SMS, eSIM management |

The fixes were verified by replacing files on a running phone. **An image built from this exact tree has not
been flashed**: it also uses UBports' standard boot ramdisk instead of the development one.

## Build
Needs Linux, docker and git: `scripts/build.sh`. Images land in `images/`.

## Flash
You need an unlocked bootloader and, from a LineageOS **23.2** build for fogos, `boot.img`,
`vendor_boot.img`, `dtbo.img`, `vbmeta.img`, `vbmeta_system.img` and `vendor.img`. They are not
included here, and LineageOS's download server no longer offers 23.2 for this phone.
Then: `scripts/flash.sh <that directory>`.

## Fixes worth knowing about
- **Data calls fail with status 4100:** the vendor's `netmgrd` waits for Android's `netd`, which Halium does not
  run. A stand-in (`netd-stub.py`) answers it.
- **"Settings 'Address' missing":** the vendor RIL reports a dual-stack call as alternating IPv6-only and
  IPv4-only entries. `patches/ofono-binder-plugin-dual-stack.patch` merges them.
- **No auto-connect after boot:** NetworkManager's oFono plugin never rechecked which saved profile fits the
  modem. `patches/network-manager-ofono-recheck.patch`.
- **Fingerprint:** `goodix_fod_mmi` took the GPIO the FPC sensor needs, so it is not loaded. The stable
  `biometryd` expects an Android library the Halium image lacks; the build fetches UBports' CI backport, which
  talks to the HAL directly.
- **NFC:** the vendor's AIDL HAL is not started by itself, and `nfcd` needs the newer binder protocol.

`scripts/build-libs.sh` builds the two patched libraries and fetches `biometryd` into `overlay/`; `scripts/build.sh` runs it. A system
update on the phone can overwrite them.

See [NOTES.md](NOTES.md) for open work.

## Credits and licence
`overlay/system/usr/lib/fogos/netd-stub.py` comes from
[alpha-liu-01/stone-ut](https://github.com/alpha-liu-01/stone-ut) (GPL-3.0), whose kernel patches and
Halium config were also the starting point here. Built with UBports'
halium-generic-adaptation-build-tools. This repository is GPL-3.0 (`LICENSE`); the kernel patch
applies to LineageOS's kernel and is GPL-2.0 like it.
