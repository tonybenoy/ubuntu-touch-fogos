# Generate udev rules from the device's Android ueventd.rc files (needed for non-root GPU access).
cat /android/system/etc/ueventd.rc /android/vendor/etc/ueventd.rc |
    awk '/^\/dev\// { sub(/^\/dev\//, "", $1); printf "ACTION==\"add\", KERNEL==\"%s\", OWNER=\"%s\", GROUP=\"%s\", MODE=\"%s\"\n", $1, $3, $4, $2 }' |
    tr -d '\r' >/etc/udev/rules.d/70-fogos.rules
