# Working notes (2026-12-27)

## Open
- **Test by hand:** reading an NFC tag, Bluetooth pairing, audio, GPS.
- `biometryd` comes from a UBports CI suite (`24.04-2.x_-_PR_biometryd_54`); move to the stable package once merged.
- **Docker:** the running kernel lacks `POSIX_MQUEUE`, `CGROUP_PIDS`, `CGROUP_DEVICE`, `BRIDGE_NETFILTER` and
  `NETFILTER_XT_MATCH_ADDRTYPE`. A first attempt changed vendor module symbol CRCs and was reverted.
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
