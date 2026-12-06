#!/bin/bash
# Maginat Store 0.1.4 in stile "gestore programmi" (home con banner, categorie, scheda dettaglio), testi neri in Liberation Serif. Da root.
#   bash installa-negozio-016.sh              installa
#   bash installa-negozio-016.sh ripristina   torna al Store di prima
set -e
[ "$(id -u)" = 0 ] || { echo "Serve root"; exit 1; }
QUI="$(cd "$(dirname "$0")" && pwd)/nuovo2"
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
OVL=/root/magi-overlay
BK=/root/backup-negozio-016
F=usr/bin/maginat-negozio
if [ "$1" = ripristina ]; then
  [ -d "$BK" ] || { echo "Nessun backup in $BK"; exit 1; }
  cp -a "$BK/img/$F" /mnt/lfs/$F; cp -a "$BK/ovl/$F" "$OVL/$F"
  echo "RIPRISTINATO-NEGOZIO"; exit 0
fi
[ -f "$QUI/maginat-negozio" ] || { echo "Manca $QUI/maginat-negozio"; exit 1; }
grep -q "stile_nero" /mnt/lfs/usr/share/maginat/maginat_ui.py || { echo "maginat_ui.py dell'immagine senza stile_nero: lancia prima installa-grafica-015.sh"; exit 1; }
python3 -m py_compile "$QUI/maginat-negozio"
rm -rf "$QUI/__pycache__"
for base in /mnt/lfs "$OVL"; do
  n=$([ "$base" = /mnt/lfs ] && echo img || echo ovl)
  [ -f "$base/$F" ] || { echo "Manca $base/$F"; exit 1; }
  mkdir -p "$BK/$n/$(dirname "$F")"; [ -e "$BK/$n/$F" ] || cp -a "$base/$F" "$BK/$n/$F"
  install -m 755 -o root -g root "$QUI/maginat-negozio" "$base/$F"
done
cmp "$QUI/maginat-negozio" /mnt/lfs/$F && cmp "$QUI/maginat-negozio" "$OVL/$F"
echo "FATTO-NEGOZIO (backup in $BK, ripristino: bash $0 ripristina)"
