#!/usr/bin/env bash
# Build the SELinux shim for Android arm64 without an NDK: bionic's libc/libdl are stood in by
# empty libraries with the same names, so the real ones resolve the symbols on the phone.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
T=$(mktemp -d)
C=("$(ls -d ../workdir/downloads/linux-x86/clang-r*/bin | head -1)/clang" --target=aarch64-linux-android30 -fPIC -shared -nostdlib -fuse-ld=lld -Wl,--hash-style=both)
printf 'void open(){} void write(){} void close(){} void access(){} void strdup(){} void strlen(){}\n' >"$T/c.c"
printf 'void dlsym(){}\n' >"$T/dl.c"
"${C[@]}" -w -Wl,-soname,libc.so "$T/c.c" -o "$T/libc.so"
"${C[@]}" -w -Wl,-soname,libdl.so "$T/dl.c" -o "$T/libdl.so"
"${C[@]}" -Oz -s -ffreestanding -fno-builtin -Wl,-z,max-page-size=4096 -Wl,-soname,libfogos_selinux_shim.so \
    fogos_selinux_shim.c "$T/libc.so" "$T/libdl.so" -o libfogos_selinux_shim.so
rm -rf "$T"
