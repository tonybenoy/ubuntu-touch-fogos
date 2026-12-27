#!/bin/sh
# Runs inside the libs/Dockerfile container. $1 = work directory with the three sources, $2 = overlay root.
set -eu
W=$1 OUT=$2/usr/lib/aarch64-linux-gnu
L=/sysroot/usr/lib/aarch64-linux-gnu
export PKG_CONFIG_LIBDIR=$L/pkgconfig:/sysroot/usr/share/pkgconfig PKG_CONFIG_SYSROOT_DIR=/sysroot

apply() { # $1 = debian/patches directory, $2.. = extra patches
    d=$1; shift
    for p in $(grep -vE '^[[:space:]]*(#|$)' "$d/series"); do patch -p1 -s --no-backup-if-mismatch <"$d/$p"; done
    for p; do patch -p1 -s --no-backup-if-mismatch <"$p"; done
}

cd $W/ofono-binder-plugin
apply $W/ofono-packaging/debian/patches $W/patches/ofono-binder-plugin-dual-stack.patch
CC="aarch64-linux-gnu-gcc -L$L -Wl,-rpath-link=$L -Wl,-rpath-link=/sysroot/lib/aarch64-linux-gnu"
LIBRARY_PATH=$L make -j"$(nproc)" release OFONO_PKG=ofono-sailfish LIBDIR=usr/lib/aarch64-linux-gnu CC="$CC" KEEP_SYMBOLS=1
install -D -m644 build/release/binderplugin.so $OUT/ofono-sailfish/plugins/binderplugin.so
aarch64-linux-gnu-strip $OUT/ofono-sailfish/plugins/binderplugin.so

cd $W/network-manager
apply debian/patches $W/patches/network-manager-ofono-recheck.patch
# meson also runs the host's pkg-config, so the sysroot settings go to the cross one only.
printf '#!/bin/sh\nPKG_CONFIG_LIBDIR=%s PKG_CONFIG_SYSROOT_DIR=/sysroot exec pkg-config "$@"\n' "$PKG_CONFIG_LIBDIR" >/tmp/pc && chmod +x /tmp/pc
unset PKG_CONFIG_LIBDIR PKG_CONFIG_SYSROOT_DIR
cat >/tmp/cross <<X
[binaries]
c = 'aarch64-linux-gnu-gcc'
cpp = 'aarch64-linux-gnu-g++'
ar = 'aarch64-linux-gnu-ar'
strip = 'aarch64-linux-gnu-strip'
pkgconfig = '/tmp/pc'
[built-in options]
c_args = ['-isystem/sysroot/usr/include', '-isystem/sysroot/usr/include/aarch64-linux-gnu']
c_link_args = ['-L$L', '-Wl,-rpath-link=$L', '-Wl,-rpath-link=/sysroot/lib/aarch64-linux-gnu']
[host_machine]
system = 'linux'
cpu_family = 'aarch64'
cpu = 'aarch64'
endian = 'little'
X
meson setup build-arm64 --cross-file /tmp/cross --prefix=/usr --libdir=lib/aarch64-linux-gnu \
  -Dofono=true -Dppp=false -Dintrospection=false -Dvapi=false -Ddocs=false -Dtests=no -Dqt=false -Dnmtui=false \
  -Dnm_cloud_setup=false -Dovs=false -Dmodem_manager=true -Dteamdctl=false -Dbluez5_dun=false -Dcrypto=gnutls \
  -Dfirewalld_zone=false -Debpf=false -Dudev_dir=/lib/udev -Dsystemdsystemunitdir=/lib/systemd/system \
  -Ddbus_conf_dir=/usr/share/dbus-1/system.d \
  -Dmobile_broadband_provider_info_database=/usr/share/mobile-broadband-provider-info/serviceproviders.xml \
  -Diptables=/usr/sbin/iptables -Dnft=/usr/sbin/nft -Ddnsmasq=/usr/sbin/dnsmasq -Dmodprobe=/sbin/modprobe
ninja -C build-arm64 src/core/devices/wwan/libnm-device-plugin-wwan.so src/core/devices/wwan/libnm-wwan.so
# Must match the NetworkManager version in the rootfs (1.46.0).
N=$OUT/NetworkManager/1.46.0/libnm-wwan.so
install -D -m644 build-arm64/src/core/devices/wwan/libnm-wwan.so $N
aarch64-linux-gnu-strip $N
patchelf --remove-rpath $N
