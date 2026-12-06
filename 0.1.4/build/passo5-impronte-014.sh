#!/bin/bash
# Maginat 0.1.4 - passo 5: lettori di impronte (libgusb, libfprint, fprintd). Rilanciabile.
# DENTRO la chroot (/root/lfs-entra.sh).
# Uso:  bash passo5-impronte-014.sh   |   DA=2 bash passo5-impronte-014.sh   (riparte dal passo 2)
set -e
exec > >(tee -a /sources/passo5-014.log) 2>&1
DA=${DA:-1}
cd /sources
for f in libgusb-0.4.9.tar.gz libfprint-v1.94.10.tar.gz fprintd-v1.94.5.tar.gz; do
  [ -f "$f" ] || { echo "MANCA /sources/$f"; exit 1; }
done
echo "== spazio libero: $(df -h / | tail -1 | awk '{print $4}')"
PKG=/sources/pacchetto-014/root
mkdir -p "$PKG"
installa() { cp -a "$PKG"/. /; ldconfig; }
# mo: passa a meson solo le opzioni che esistono davvero in questo sorgente
mo() { for o in "$@"; do k=${o%%=*}; k=${k#-D}; if grep -q -E "option\( *'$k'" meson.options meson_options.txt 2>/dev/null; then printf '%s ' "$o"; else echo "   (opzione assente, saltata: $k)" >&2; fi; done; }

if [ "$DA" -le 1 ]; then
echo "== 1/3 libgusb 0.4.9"
rm -rf libgusb-0.4.9; tar xf libgusb-0.4.9.tar.gz; cd libgusb-0.4.9
OPT=$(mo -Dintrospection=false -Dvapi=false -Ddocs=false -Dtests=false)
meson setup build --prefix=/usr --buildtype=release $OPT
ninja -C build
DESTDIR=$PKG ninja -C build install
installa; cd /sources
fi

if [ "$DA" -le 2 ]; then
echo "== 2/3 libfprint 1.94.10"
rm -rf libfprint-v1.94.10; tar xf libfprint-v1.94.10.tar.gz; cd libfprint-v1.94.10
OPT=$(mo -Dintrospection=false -Ddoc=false -Dgtk-examples=false -Dinstalled-tests=false)
meson setup build --prefix=/usr --buildtype=release $OPT
ninja -C build
DESTDIR=$PKG ninja -C build install
installa; cd /sources
fi

if [ "$DA" -le 3 ]; then
echo "== 3/3 fprintd 1.94.5"
rm -rf fprintd-v1.94.5; tar xf fprintd-v1.94.5.tar.gz; cd fprintd-v1.94.5
echo "-- opzioni disponibili: $(grep -o -E "option\( *'[A-Za-z0-9_-]+'" meson.options meson_options.txt 2>/dev/null | sed -E "s/.*'(.*)'/\1/" | tr '\n' ' ')"
OPT=$(mo -Dpam=true -Dman=false -Dsystemd=false -Dgtk_doc=false -Dpam_modules_dir=/usr/lib/security)
meson setup build --prefix=/usr --sysconfdir=/etc --localstatedir=/var --buildtype=release $OPT
ninja -C build
DESTDIR=$PKG ninja -C build install
installa; cd /sources
fi

echo
echo "== CONTROLLO =="
echo "-- libgusb / libfprint:"; ls -l /usr/lib/libgusb.so.2 /usr/lib/libfprint-2.so.2 2>&1 | sed 's/^ls: //'
echo "-- fprintd:";             ls -l /usr/libexec/fprintd /usr/bin/fprintd-enroll /usr/bin/fprintd-verify 2>&1 | sed 's/^ls: //'
echo "-- PAM:";                 ls -l /usr/lib/security/pam_fprintd.so 2>&1 | sed 's/^ls: //'
echo "-- polkit/dbus/udev:";    ls /usr/share/polkit-1/actions/net.reactivated.fprint.device.policy /usr/share/dbus-1/system.d/net.reactivated.Fprint.conf /usr/share/dbus-1/system-services/net.reactivated.Fprint.service /usr/lib/udev/rules.d/70-libfprint-2.rules 2>&1 | sed 's/^ls: //'
echo "-- ldd fprintd (librerie mancanti):"; ldd /usr/libexec/fprintd 2>&1 | grep -i "not found" || echo "nessuna"
echo "-- spazio libero: $(df -h / | tail -1 | awk '{print $4}')"
tar -C "$PKG" -cf /sources/pacchetto-014-tutto.tar .
echo "File del pacchetto: $(tar -tf /sources/pacchetto-014-tutto.tar | wc -l)  Dimensione: $(du -h /sources/pacchetto-014-tutto.tar | cut -f1)"
echo PASSO5-FINITO
