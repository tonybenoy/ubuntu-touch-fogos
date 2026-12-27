#!/usr/bin/env bash
# Build boot.img and system.img in an Ubuntu 24.04 container (the 5.4 kernel's host tools need
# OpenSSL's ENGINE API, which newer distributions no longer ship). Needs docker and git.
# Usage: scripts/build.sh      -> images/boot.img, images/system.img
set -euo pipefail
ROOT=$(dirname "$(dirname "$(readlink -f "$0")")")
cd "$ROOT"
TOOLS_REV=585716f65a0fd5dc46efe7a552e4b5213fdbfb0d
KERNEL_REV=c63a2b5a1b970f8b9a231ea6a536a14bad15eab2
if [ ! -d build-tools ]; then
    git clone -q https://gitlab.com/ubports/porting/community-ports/halium-generic-adaptation-build-tools.git build-tools
    git -C build-tools checkout -q $TOOLS_REV
fi
K=workdir/downloads/android_kernel_motorola_sm6375
if [ ! -d $K ]; then
    mkdir -p $K
    git -C $K init -q
    git -C $K fetch -q --depth 1 https://github.com/LineageOS/android_kernel_motorola_sm6375.git $KERNEL_REV
    git -C $K checkout -q FETCH_HEAD
    git -C $K apply "$ROOT/kernel-patches/fogos-halium.diff"
    cp kernel-patches/halium.config $K/arch/arm64/configs/vendor/halium.config
fi
scripts/build-libs.sh
docker build -q -t fogos-build - <<'DOCKER'
FROM ubuntu:24.04
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    bash git curl wget ca-certificates perl python3 make gcc g++ bc bison flex cpio xz-utils lz4 gzip \
    kmod libssl-dev libelf-dev libc6-dev libstdc++-13-dev fakeroot e2fsprogs rsync xxd android-sdk-libsparse-utils
DOCKER
docker run --rm -u "$(id -u):$(id -g)" -e HOME=/tmp -v "$ROOT:$ROOT" -w "$ROOT" \
    fogos-build build-tools/build.sh -b workdir
# Assembled as root in the container; "losetup" is made to fail so the UBports script builds the
# ext4 image with mke2fs -d instead of mounting it.
docker run --rm -v "$ROOT:$ROOT" -w "$ROOT" -e OWNER="$(id -u):$(id -g)" fogos-build bash -c '
  set -e
  printf "#!/bin/sh\n[ \"\$1\" = losetup ] && exit 1\nexec \"\$@\"\n" > /usr/local/bin/sudo && chmod +x /usr/local/bin/sudo
  rm -rf ota images; mkdir -p ota images
  build-tools/prepare-fake-ota.sh out/device_fogos.tar.xz ota
  build-tools/system-image-from-ota.sh ota/ubuntu_command images
  cp workdir/tmp/partitions/boot.img images/boot.img
  chown -R "$OWNER" ota images'
(cd images && sha256sum boot.img system.img >SHA256SUMS)
echo "images ready in $ROOT/images"
