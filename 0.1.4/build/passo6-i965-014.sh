#!/bin/bash
# Maginat 0.1.4 - passo 6: driver video Intel "i965" (VA-API per le GPU Intel PRIMA di Broadwell).
# Da lanciare DENTRO il chroot (/root/lfs-entra.sh). Rilanciabile.
# Installa in /sources/pacchetto-014/root (cartella di raccolta dei passi 1-5) e poi in /.
set -e
exec > >(tee -a /sources/passo6-014.log) 2>&1
cd /sources
F=intel-vaapi-driver-2.4.1.tar.bz2
[ -f "$F" ] || { echo "MANCA /sources/$F"; exit 1; }
echo "== spazio libero: $(df -h / | tail -1 | awk '{print $4}')"

echo "== requisiti"
for m in libva libva-drm libdrm libdrm_intel; do
  if pkg-config --exists $m; then echo "  $m $(pkg-config --modversion $m)"; else echo "  MANCA $m"; MANCA=1; fi
done
pkg-config --exists libva-x11 && echo "  libva-x11 $(pkg-config --modversion libva-x11)" || echo "  libva-x11 assente (si compila senza X11)"
echo "  cartella driver di libva: $(pkg-config --variable=driverdir libva)"
[ -z "$MANCA" ] || { echo "ERRORE: mancano dei requisiti"; exit 1; }

PKG=/sources/pacchetto-014/root
mkdir -p "$PKG"

echo "== compilo intel-vaapi-driver 2.4.1"
rm -rf intel-vaapi-driver-2.4.1; tar xf "$F"; cd intel-vaapi-driver-2.4.1
CFLAGS="-O2 -std=gnu17 -Wno-error -Wno-incompatible-pointer-types -Wno-implicit-function-declaration -Wno-int-conversion" \
CXXFLAGS="-O2 -Wno-error" \
./configure --prefix=/usr --disable-wayland --disable-static
make -j"$(nproc)"
make DESTDIR=$PKG install
cd /sources

echo "== strip e installazione"
find "$PKG" -name 'i965_drv_video.so' -exec strip --strip-unneeded {} \;
cp -a "$PKG"/. /
ldconfig

echo
echo "== CONTROLLO =="
D=$(pkg-config --variable=driverdir libva)
ls -l "$D"/i965_drv_video.so "$D"/iHD_drv_video.so 2>&1 | sed 's/^ls: //'
echo "-- librerie mancanti del driver (deve essere vuoto):"
ldd "$D"/i965_drv_video.so | grep "not found" || true
echo "-- file nel pacchetto raccolto:"
find "$PKG" -name '*i965*' -o -name 'intel_vaapi*' | head
tar -C "$PKG" -cf /sources/pacchetto-014-tutto.tar .
echo "pacchetto-014-tutto.tar: $(tar -tf /sources/pacchetto-014-tutto.tar | wc -l) file, $(du -h /sources/pacchetto-014-tutto.tar | cut -f1)"
echo "-- spazio libero: $(df -h / | tail -1 | awk '{print $4}')"
echo PASSO6-FINITO
