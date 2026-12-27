# Working notes (2026-12-27)

## Open
- **Fingerprint unlock:** the FPC HAL reports ok, but `biometryd` crashes: the Android-side library
  `libbiometry_fp_api.so` is missing from the Halium system image.
- **NFC:** the vendor HAL is AIDL (`android.hardware.nfc` INfc/default, Samsung, `/dev/sec-nfc`); `nfcd-binder-plugin`
  1.2.1 does not connect to it.
- **Docker:** needs kernel options. A first attempt changed vendor module symbol CRCs and was reverted.
- **USB tethering:** not set up. `usb-moded` can fail with `configs/c.1: Device or resource busy`, probably because
  of the development debug gadget.
- A full image from this tree has not been flashed.
- Without a debug shell there is no root access over USB if a boot fails.

## Facts that cost time to find
- `scripts/build-libs.sh` pins mer-hybris ofono-binder-plugin 1.1.33 and the UBports packaging repos (24.04-2.x).
  The UBports `debian/patches` are not pre-applied in those trees.
- `libnm-wwan.so` must match the rootfs NetworkManager version (1.46.0).
- The kernel patch includes new files; regenerate it with them (`git add -A` on a temporary index).
- Failed boots can switch the active slot: `fastboot --set-active=b`.
- Keep the mobile profile's `autoconnect` off: indicator-network activates the connection itself.
