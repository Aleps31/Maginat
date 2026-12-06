#!/bin/bash
# Maginat 0.1.4 - Maginat Lingua nello stile tecnico del Negozio e di Maginat USB. Da root, FUORI dalla chroot.
#   bash installa-lingua-018.sh              installa
#   bash installa-lingua-018.sh ripristina   torna alla versione di prima
set -e
[ "$(id -u)" = 0 ] || { echo "Serve root"; exit 1; }
[ -d /sources ] && { echo "Sei dentro la chroot: esci"; exit 1; }
QUI="$(cd "$(dirname "$0")" && pwd)/nuovo4"
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
OVL=/root/magi-overlay
BK=/root/backup-lingua-018
F=usr/bin/maginat-lingua
if [ "$1" = ripristina ]; then
  [ -d "$BK" ] || { echo "Nessun backup in $BK"; exit 1; }
  cp -a "$BK/img/$F" /mnt/lfs/$F; cp -a "$BK/ovl/$F" "$OVL/$F"
  echo "RIPRISTINATO-LINGUA"; exit 0
fi
[ -f "$QUI/maginat-lingua" ] || { echo "Manca $QUI/maginat-lingua"; exit 1; }
python3 -m py_compile "$QUI/maginat-lingua"; rm -rf "$QUI/__pycache__"
grep -q "stile_nero" /mnt/lfs/usr/share/maginat/maginat_ui.py || { echo "maginat_ui.py senza stile_nero"; exit 1; }
for base in /mnt/lfs "$OVL"; do
  [ -f "$base/$F" ] || { echo "Manca $base/$F"; exit 1; }
  for k in "def scrivi" "def senza_password" "def salva"; do
    grep -q "$k" "$base/$F" || { echo "ATTENZIONE: $base/$F e' diverso dall'atteso ($k): non tocco niente"; exit 1; }
  done
done
for base in /mnt/lfs "$OVL"; do
  n=$([ "$base" = /mnt/lfs ] && echo img || echo ovl)
  mkdir -p "$BK/$n/$(dirname "$F")"; [ -e "$BK/$n/$F" ] || cp -a "$base/$F" "$BK/$n/$F"
  install -m 755 -o root -g root "$QUI/maginat-lingua" "$base/$F"
  cmp "$QUI/maginat-lingua" "$base/$F"
done
echo "FATTO-LINGUA (backup in $BK, ripristino: bash $0 ripristina)"
