#!/bin/bash
# Installa l'app "Maginat USB" (scrive una ISO su una chiavetta) nell'immagine e nell'overlay
set -e
D=/home/alessandropisanu/Scaricati/Maginat/v0.1.4
T=/root/maginat-usb-tmp
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
if [ "$1" = ripristina ]; then
  for R in /mnt/lfs /root/magi-overlay; do
    rm -f $R/usr/bin/maginat-usb $R/usr/sbin/maginat-usb-scrivi $R/usr/share/applications/maginat-usb.desktop $R/usr/share/pixmaps/maginat-usb.png
    find $R/usr/share/icons/hicolor -name 'maginat-usb.png' -delete 2>/dev/null || true
  done
  echo RIPRISTINATO; exit 0
fi
[ -f "$D/maginat-usb-014.tar" ] || { echo "ERRORE: manca $D/maginat-usb-014.tar"; exit 1; }
[ -f /mnt/lfs/usr/share/maginat/maginat_ui.py ] || { echo "ERRORE: immagine non montata o senza maginat_ui.py"; exit 1; }
[ -x /mnt/lfs/usr/bin/maginat-askpass ] || echo "(attenzione: manca /usr/bin/maginat-askpass nell'immagine)"
rm -rf $T; mkdir -p $T; tar -xf "$D/maginat-usb-014.tar" -C $T
for R in /mnt/lfs /root/magi-overlay; do
  mkdir -p $R/usr/bin $R/usr/sbin $R/usr/share/applications $R/usr/share/pixmaps
  install -m 755 $T/maginat-usb $R/usr/bin/maginat-usb
  install -m 755 $T/maginat-usb-scrivi $R/usr/sbin/maginat-usb-scrivi
  install -m 644 $T/maginat-usb.desktop $R/usr/share/applications/maginat-usb.desktop
  install -m 644 $T/ic-64.png $R/usr/share/pixmaps/maginat-usb.png
  H=$R/usr/share/icons/hicolor
  IDX=/mnt/lfs/usr/share/icons/hicolor/index.theme
  for n in 16 22 24 32 48 64 128 256; do
    if grep -q "^\[${n}x${n}/apps\]" $IDX; then
      mkdir -p $H/${n}x${n}/apps
      install -m 644 $T/ic-$n.png $H/${n}x${n}/apps/maginat-usb.png
    else
      echo "(manca la cartella ${n}x${n}/apps nel tema: saltata)"
    fi
  done
done
chroot /mnt/lfs /usr/bin/env -i PATH=/usr/bin:/bin:/usr/sbin bash -c 'gtk-update-icon-cache -f -t /usr/share/icons/hicolor; update-desktop-database /usr/share/applications 2>/dev/null; true'
cp -f /mnt/lfs/usr/share/icons/hicolor/icon-theme.cache /root/magi-overlay/usr/share/icons/hicolor/icon-theme.cache
[ -f /mnt/lfs/usr/share/applications/mimeinfo.cache ] && cp -f /mnt/lfs/usr/share/applications/mimeinfo.cache /root/magi-overlay/usr/share/applications/ || true
chroot /mnt/lfs /usr/bin/python3 -c "import ast;ast.parse(open('/usr/bin/maginat-usb').read());ast.parse(open('/usr/sbin/maginat-usb-scrivi').read());print('sintassi ok')"
rm -rf $T
ls -l /mnt/lfs/usr/bin/maginat-usb /mnt/lfs/usr/sbin/maginat-usb-scrivi /mnt/lfs/usr/share/applications/maginat-usb.desktop
echo USB-APP-OK
