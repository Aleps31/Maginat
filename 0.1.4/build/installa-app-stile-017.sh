#!/bin/bash
# Maginat 0.1.4 - Maginat USB e Comandi Maginat nello stile tecnico del Negozio. Da root, FUORI dalla chroot.
#   bash installa-app-stile-017.sh              installa
#   bash installa-app-stile-017.sh ripristina   torna alle versioni di prima
set -e
[ "$(id -u)" = 0 ] || { echo "Serve root"; exit 1; }
[ -d /sources ] && { echo "Sei dentro la chroot: esci"; exit 1; }
QUI="$(cd "$(dirname "$0")" && pwd)/nuovo3"
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
OVL=/root/magi-overlay
BK=/root/backup-app-stile-017
FILES="usr/bin/maginat-usb usr/bin/maginat-comandi"
if [ "$1" = ripristina ]; then
  [ -d "$BK" ] || { echo "Nessun backup in $BK"; exit 1; }
  for f in $FILES; do cp -a "$BK/img/$f" /mnt/lfs/$f; cp -a "$BK/ovl/$f" "$OVL/$f"; done
  echo "RIPRISTINATO-APP-STILE"; exit 0
fi
for f in $FILES; do
  [ -f "$QUI/$(basename $f)" ] || { echo "Manca $QUI/$(basename $f)"; exit 1; }
  python3 -m py_compile "$QUI/$(basename $f)"
done
rm -rf "$QUI/__pycache__"
grep -q "stile_nero" /mnt/lfs/usr/share/maginat/maginat_ui.py || { echo "maginat_ui.py senza stile_nero: lancia prima installa-grafica-015.sh"; exit 1; }
for base in /mnt/lfs "$OVL"; do
  n=$([ "$base" = /mnt/lfs ] && echo img || echo ovl)
  for f in $FILES; do
    [ -f "$base/$f" ] || { echo "Manca $base/$f"; exit 1; }
    mkdir -p "$BK/$n/$(dirname "$f")"; [ -e "$BK/$n/$f" ] || cp -a "$base/$f" "$BK/$n/$f"
    install -m 755 -o root -g root "$QUI/$(basename $f)" "$base/$f"
    cmp "$QUI/$(basename $f)" "$base/$f"
  done
done
echo "FATTO-APP-STILE (backup in $BK, ripristino: bash $0 ripristina)"
