#!/bin/bash
# Maginat 0.1.4 - giochi: figure delle carte (J, Q, K) rimpicciolite + suoni (carta, giro, fiche, vittoria, sconfitta) + menu Tavolo > Suoni.
# Da ROOT, FUORI dalla chroot. Rilanciabile. Backup: /root/backup-giochi-carte-suoni-014/ . Ripristino: bash installa-giochi-carte-suoni-014.sh ripristina
set -e
T=${T:-/home/alessandropisanu/Scaricati/Maginat/v0.1.4/giochi-carte-suoni-014.tar}
B=/root/backup-giochi-carte-suoni-014
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
mkdir -p "$B/immagine" "$B/overlay"
if [ "$1" = "ripristina" ]; then
  for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
    d=${n%%:*}; R=${n#*:}
    (cd "$B/$d" && find . -type f) | while read -r f; do cp -p "$B/$d/$f" "$R/$f"; done
    rm -rf "$R/usr/share/maginat/giochi/suoni"
  done
  echo RIPRISTINATO; exit 0
fi
[ -f "$T" ] || { echo "ERRORE: manca $T"; exit 1; }
TMP=$(mktemp -d); tar -xf "$T" -C "$TMP"
LISTA=$(cd "$TMP" && find usr -type f)
for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
  d=${n%%:*}; R=${n#*:}
  for f in $LISTA; do
    if [ -e "$R/$f" ] && [ ! -e "$B/$d/$f" ]; then mkdir -p "$B/$d/$(dirname "$f")"; cp -p "$R/$f" "$B/$d/$f"; fi
  done
  (cd "$TMP" && tar -cf - usr) | tar -C "$R" -xpf - --no-same-owner
  echo "== $d: $(echo "$LISTA" | wc -l) file"
done
rm -rf "$TMP"
for p in paplay pw-play aplay; do [ -x /mnt/lfs/usr/bin/$p ] && echo "lettore audio nell'immagine: $p"; done
echo FATTO-GIOCHI-CARTE-SUONI
