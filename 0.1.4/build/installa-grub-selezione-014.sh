#!/bin/bash
# Maginat 0.1.4 - voce selezionata del menu GRUB: riga gialla con bordo bianco (al posto della pillola bianca).
# Da ROOT, FUORI dalla chroot. Rilanciabile. Backup: /root/backup-grub-selezione-014/ . Ripristino: bash installa-grub-selezione-014.sh ripristina
set -e
T=${T:-/home/alessandropisanu/Scaricati/Maginat/v0.1.4/grub-selezione-014.tar}
B=/root/backup-grub-selezione-014
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
mkdir -p "$B/immagine" "$B/overlay"
if [ "$1" = "ripristina" ]; then
  for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
    d=${n%%:*}; R=${n#*:}
    (cd "$B/$d" && find . -type f) | while read -r f; do cp -p "$B/$d/$f" "$R/$f"; done
  done
  echo RIPRISTINATO; exit 0
fi
[ -f "$T" ] || { echo "ERRORE: manca $T"; exit 1; }
TMP=$(mktemp -d); tar -xf "$T" -C "$TMP"
LISTA=$(cd "$TMP" && find usr -type f)
for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
  d=${n%%:*}; R=${n#*:}
  for f in $LISTA; do
    [ -e "$B/$d/$f" ] || { mkdir -p "$B/$d/$(dirname "$f")"; cp -p "$R/$f" "$B/$d/$f"; }
  done
  (cd "$TMP" && tar -cf - usr) | tar -C "$R" -xpf - --no-same-owner
  echo "== $d: $(echo "$LISTA" | wc -l) file"
done
rm -rf "$TMP"
echo FATTO-GRUB-SELEZIONE
