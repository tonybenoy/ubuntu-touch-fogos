#!/usr/bin/env bash
# Fail if the rootfs' lomiri needs a qtmir symbol that its qtmir library does not export
# (a half-rebuilt nightly boots to a spinner).
set -euo pipefail
ROOT=$(dirname "$(dirname "$(readlink -f "$0")")")
NM=$(ls -d "$ROOT"/port/fogos/workdir/downloads/linux-x86/clang-r*/bin | head -1)/llvm-nm
T=$(mktemp -d)
tar -xzf "$1" -C "$T" --wildcards '*usr/bin/lomiri' '*usr/lib/aarch64-linux-gnu/libqt5mir*server.so*'
bin=$(find "$T" -type f -path '*usr/bin/lomiri'); lib=$(find "$T" -type f -name 'libqt5mir*server.so*')
missing=$(comm -23 <("$NM" -D --undefined-only "$bin" | awk '{print $NF}' | grep qtmir | sed 's/@.*//' | sort -u) \
                   <("$NM" -D --defined-only "$lib" | awk '{print $NF}' | sed 's/@.*//' | sort -u))
rm -rf "$T"
[ -z "$missing" ] || { echo "lomiri/qtmir mismatch: $missing"; exit 1; }
echo "lomiri and qtmir match"
