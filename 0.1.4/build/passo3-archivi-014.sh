#!/bin/bash
# Maginat 0.1.4 - passo 3: gestore di archivi (7-Zip, thunar-archive-plugin, Xarchiver). Rilanciabile.
# Da lanciare DENTRO il chroot (/root/lfs-entra.sh).
# Uso:  bash passo3-archivi-014.sh   |   DA=2 bash passo3-archivi-014.sh   (riparte dal passo 2)
set -e
exec > >(tee -a /sources/passo3-014.log) 2>&1
DA=${DA:-1}
cd /sources
for f in 7zip-26.06.tar.gz thunar-archive-plugin-0.6.0.tar.xz xarchiver-0.5.4.27.tar.gz; do
  [ -f "$f" ] || { echo "MANCA /sources/$f"; exit 1; }
done
echo "== spazio libero: $(df -h / | tail -1 | awk '{print $4}')"
PKG=/sources/pacchetto-014/root
mkdir -p "$PKG"
installa() { cp -a "$PKG"/. /; ldconfig; }

if [ "$DA" -le 1 ]; then
echo "== 1/3 7-Zip 26.06 (supporto .7z e .zip)"
rm -rf 7zip-26.06; tar xf 7zip-26.06.tar.gz; cd 7zip-26.06
sed -i 's/-Werror //g' CPP/7zip/7zip_gcc.mak
for i in Bundles/Alone Bundles/Alone7z Bundles/Format7zF Bundles/SFXCon UI/Console; do
  make -C CPP/7zip/$i -f ../../cmpl_gcc.mak
done
install -vDm755 CPP/7zip/Bundles/Alone/b/g/7za CPP/7zip/Bundles/Alone7z/b/g/7zr \
                CPP/7zip/Bundles/Format7zF/b/g/7z.so CPP/7zip/UI/Console/b/g/7z \
                -t "$PKG/usr/lib/7zip/"
install -vm755 CPP/7zip/Bundles/SFXCon/b/g/7zCon "$PKG/usr/lib/7zip/7zCon.sfx"
mkdir -p "$PKG/usr/bin"
for i in 7z 7za 7zr; do
  printf '#!/bin/sh\nexec /usr/lib/7zip/%s "$@"\n' "$i" > "$PKG/usr/bin/$i"
  chmod 755 "$PKG/usr/bin/$i"
done
mkdir -p "$PKG/usr/share/doc/7zip-26.06"; cp -r DOC/. "$PKG/usr/share/doc/7zip-26.06/"
installa; cd /sources
fi

if [ "$DA" -le 2 ]; then
echo "== 2/3 thunar-archive-plugin 0.6.0 (menu col tasto destro in Thunar)"
rm -rf thunar-archive-plugin-0.6.0; tar xf thunar-archive-plugin-0.6.0.tar.xz; cd thunar-archive-plugin-0.6.0
mkdir build; cd build
meson setup .. --prefix=/usr --buildtype=release
ninja
DESTDIR=$PKG ninja install
installa; cd /sources
fi

if [ "$DA" -le 3 ]; then
echo "== 3/3 Xarchiver 0.5.4.27"
rm -rf xarchiver-0.5.4.27; tar xf xarchiver-0.5.4.27.tar.gz; cd xarchiver-0.5.4.27
sed '/TOGGLE.*prefer_unzip/s/TRUE/FALSE/' -i src/pref_dialog.c
./configure --prefix=/usr --libexecdir=/usr/libexec --docdir=/usr/share/doc/xarchiver-0.5.4.27
make
make DESTDIR=$PKG install
installa; cd /sources
update-desktop-database /usr/share/applications 2>/dev/null || true
gtk-update-icon-cache -f /usr/share/icons/hicolor 2>/dev/null || true
fi

echo
echo "== CONTROLLO =="
echo "-- 7z:";            ls -l /usr/bin/7z /usr/lib/7zip/7z.so 2>&1 | sed 's/^ls: //'
echo "-- xarchiver:";     ls -l /usr/bin/xarchiver /usr/share/applications/xarchiver.desktop 2>&1 | sed 's/^ls: //'
echo "-- plugin Thunar:"; find /usr/lib -name "*archive*" \( -name "*.so" -o -name "*.tap" \) 2>/dev/null | head
echo "-- spazio libero: $(df -h / | tail -1 | awk '{print $4}')"
tar -C "$PKG" -cf /sources/pacchetto-014-tutto.tar .
echo "File del pacchetto: $(tar -tf /sources/pacchetto-014-tutto.tar | wc -l)  Dimensione: $(du -h /sources/pacchetto-014-tutto.tar | cut -f1)"
echo PASSO3-FINITO
