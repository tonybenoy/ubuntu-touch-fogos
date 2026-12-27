#!/usr/bin/env bash
# Flash the build onto slot b of a moto g34 5G. ERASES ALL DATA on the phone. Back up first.
# Usage: scripts/flash.sh <dir with LineageOS 23.2 boot, vendor_boot, dtbo, vbmeta, vbmeta_system, vendor .img>
# Start with the unlocked phone in the bootloader. FASTBOOT=/path/to/fastboot to override.
set -euo pipefail
ROOT=$(dirname "$(dirname "$(readlink -f "$0")")")
F=${FASTBOOT:-fastboot}
L=$(readlink -f "${1:?directory with the LineageOS 23.2 images}")
for p in boot vendor_boot dtbo vbmeta vbmeta_system vendor; do [ -f "$L/$p.img" ] || { echo "missing $L/$p.img"; exit 1; }; done
(cd "$ROOT/images" && sha256sum -c --quiet SHA256SUMS)
"$F" getvar product 2>&1 | grep -q fogos || { echo "no fogos phone in the bootloader"; exit 1; }
read -rp "This ERASES everything on the phone. Type ERASE to continue: " a
[ "$a" = ERASE ] || exit 1
"$F" --set-active=b
for p in boot vendor_boot dtbo vbmeta vbmeta_system; do "$F" flash ${p}_b "$L/$p.img"; done
"$F" reboot fastboot
sleep 25
"$F" getvar is-userspace 2>&1 | grep -q yes || { echo "not in fastbootd"; exit 1; }
"$F" flash vendor_b "$L/vendor.img"
# Make room in super: Ubuntu Touch does not use these. Reflashing LineageOS brings them back.
for p in product_b system_ext_b; do
    if "$F" getvar is-logical:$p 2>&1 | grep -q ': yes'; then "$F" delete-logical-partition $p; fi
done
"$F" flash system_b "$ROOT/images/system.img"
"$F" reboot bootloader
sleep 15
"$F" erase userdata
"$F" flash boot_b "$ROOT/images/boot.img"
"$F" reboot
