#!/bin/bash
# Installa l'app "Comandi di Maginat" (menu + icona) nell'immagine e nell'overlay
set -e
D=/home/alessandropisanu/Scaricati/Maginat/v0.1.4
B=/root/backup-comandi-app-014
T=/root/comandi-app-tmp
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
if [ "$1" = ripristina ]; then
  for R in /mnt/lfs /root/magi-overlay; do
    rm -f $R/usr/bin/maginat-comandi $R/usr/share/applications/maginat-comandi.desktop $R/usr/share/pixmaps/maginat-comandi.png
    find $R/usr/share/icons/hicolor -name 'maginat-comandi.png' -delete 2>/dev/null || true
  done
  echo RIPRISTINATO; exit 0
fi
[ -f "$D/comandi-app-014.tar" ] || { echo "ERRORE: manca $D/comandi-app-014.tar"; exit 1; }
[ -f /mnt/lfs/usr/share/maginat/maginat_ui.py ] || { echo "ERRORE: immagine non montata o senza maginat_ui.py"; exit 1; }
rm -rf $T; mkdir -p $T $B; tar -xf "$D/comandi-app-014.tar" -C $T
for R in /mnt/lfs /root/magi-overlay; do
  mkdir -p $R/usr/bin $R/usr/share/applications $R/usr/share/pixmaps
  install -m 755 $T/maginat-comandi $R/usr/bin/maginat-comandi
  install -m 644 $T/maginat-comandi.desktop $R/usr/share/applications/maginat-comandi.desktop
  install -m 644 $T/ic-64.png $R/usr/share/pixmaps/maginat-comandi.png
  H=$R/usr/share/icons/hicolor
  IDX=/mnt/lfs/usr/share/icons/hicolor/index.theme
  for n in 16 22 24 32 48 64 128 256; do
    if grep -q "^\[${n}x${n}/apps\]" $IDX; then
      mkdir -p $H/${n}x${n}/apps
      install -m 644 $T/ic-$n.png $H/${n}x${n}/apps/maginat-comandi.png
    else
      echo "(manca la cartella ${n}x${n}/apps nel tema: saltata)"
    fi
  done
done
chroot /mnt/lfs /usr/bin/env -i PATH=/usr/bin:/bin:/usr/sbin bash -c 'gtk-update-icon-cache -f -t /usr/share/icons/hicolor; update-desktop-database /usr/share/applications 2>/dev/null; true'
cp -f /mnt/lfs/usr/share/icons/hicolor/icon-theme.cache /root/magi-overlay/usr/share/icons/hicolor/icon-theme.cache
[ -f /mnt/lfs/usr/share/applications/mimeinfo.cache ] && cp -f /mnt/lfs/usr/share/applications/mimeinfo.cache /root/magi-overlay/usr/share/applications/ || true
rm -rf $T
ls -l /mnt/lfs/usr/bin/maginat-comandi /mnt/lfs/usr/share/applications/maginat-comandi.desktop
echo COMANDI-APP-OK
