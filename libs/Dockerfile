# Cross-build environment for the two patched libraries. arm64 packages are unpacked into /sysroot
# (not installed), so no emulation is needed.
FROM ubuntu:24.04
RUN dpkg --add-architecture arm64 \
 && sed -i 's/^Types: deb$/Types: deb\nArchitectures: amd64/' /etc/apt/sources.list.d/ubuntu.sources \
 && for s in noble noble-updates noble-security; do echo "deb [arch=arm64] http://ports.ubuntu.com/ubuntu-ports $s main universe"; done >/etc/apt/sources.list.d/ports.list \
 && apt-get update && apt-get install -y --no-install-recommends ca-certificates \
 && echo 'deb [arch=arm64 trusted=yes] https://repo.ubports.com/ 24.04-2.x main' >/etc/apt/sources.list.d/ubports.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends git patch make pkg-config gcc libc6-dev gcc-aarch64-linux-gnu \
    g++-aarch64-linux-gnu libc6-dev-arm64-cross meson ninja-build xsltproc docbook-xsl gettext python3 \
    libglib2.0-dev-bin patchelf \
 && apt-get install -y --no-install-recommends --download-only \
    libglib2.0-dev:arm64 libmce-glib-dev:arm64 libglibutil-dev:arm64 libgbinder-dev:arm64 libgbinder-radio1-dev:arm64 \
    ofono-sailfish-dev:arm64 uuid-dev:arm64 libudev-dev:arm64 libndp-dev:arm64 libsystemd-dev:arm64 libmm-glib-dev:arm64 \
    libselinux1-dev:arm64 libaudit-dev:arm64 libgnutls28-dev:arm64 libpsl-dev:arm64 libcurl4-gnutls-dev:arm64 \
    libnewt-dev:arm64 libreadline-dev:arm64 libnetplan-dev:arm64 libyaml-dev:arm64 libpolkit-gobject-1-dev:arm64 \
    libjansson-dev:arm64 \
 && mkdir /sysroot && for d in /var/cache/apt/archives/*_arm64.deb; do dpkg -x $d /sysroot; done \
 && cd /sysroot/usr/lib/aarch64-linux-gnu && rm -f libc.so libc.a libm.so libm.a libm-*.a libpthread.a libdl.a librt.a libc_nonshared.a
