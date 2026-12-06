#!/bin/bash
# Maginat 0.1.4 - menu GRUB con testi in serif (Liberation Serif, stile Times New Roman) e senza frasi di aiuto in basso
# Da ROOT, FUORI dalla chroot. Rilanciabile. Backup: /root/backup-grub-serif-014/ . Ripristino: bash installa-grub-serif-014.sh ripristina
set -e
T=${T:-/home/alessandropisanu/Scaricati/Maginat/v0.1.4/grub-serif-014.tar}
B=/root/backup-grub-serif-014
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
if [ "$1" = ripristina ]; then
  for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
    d=${n%%:*}; R=${n#*:}
    [ -d "$B/$d" ] || { echo "nessun backup per $d"; continue; }
    (cd "$B/$d" && find . -type f ! -name NUOVI.txt) | while read -r f; do cp -p "$B/$d/$f" "$R/$f"; done
    [ -f "$B/$d/NUOVI.txt" ] && while read -r f; do rm -f "$R/$f"; done < "$B/$d/NUOVI.txt"
  done
  echo RIPRISTINATO; exit 0
fi
[ -s "$T" ] || { echo "ERRORE: manca $T"; exit 1; }
TMP=$(mktemp -d); tar -xf "$T" -C "$TMP"
LISTA=$(cd "$TMP" && find usr -type f)
for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
  d=${n%%:*}; R=${n#*:}
  [ -d "$R" ] || { echo "ERRORE: manca $R"; exit 1; }
  if [ ! -f "$B/$d/NUOVI.txt" ]; then
    mkdir -p "$B/$d"; : > "$B/$d/NUOVI.txt"
    for f in $LISTA; do
      if [ -e "$R/$f" ]; then mkdir -p "$B/$d/$(dirname "$f")"; cp -p "$R/$f" "$B/$d/$f"; else echo "$f" >> "$B/$d/NUOVI.txt"; fi
    done
  fi
  (cd "$TMP" && tar -cf - usr) | tar -C "$R" -xpf - --no-same-owner
  echo "== $d: $(echo "$LISTA" | wc -l) file; sfondi: $(ls $R/usr/share/maginat/grub/background*.jpg | wc -l) (4)"
done
rm -rf "$TMP"
echo FATTO-GRUB-SERIF
