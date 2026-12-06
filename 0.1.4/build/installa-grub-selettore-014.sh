#!/bin/bash
# Maginat 0.1.4 - menu GRUB con il logo Maginat come selettore (al posto di frecce e icone colorate)
# Da ROOT, FUORI dalla chroot. Rilanciabile. Backup: /root/backup-grub-selettore-014/ . Ripristino: bash installa-grub-selettore-014.sh ripristina
set -e
T=${T:-/home/alessandropisanu/Scaricati/Maginat/v0.1.4/grub-selettore-014.tar}
B=/root/backup-grub-selettore-014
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
  echo "== $d: $(echo "$LISTA" | wc -l) file; select_w.png: $(identify -format '%wx%h' $R/usr/share/maginat/grub/select_w.png 2>/dev/null || echo '?') (56x36); item_pixmap_style rimasti: $(grep -c item_pixmap_style $R/usr/share/maginat/grub/theme*.txt | awk -F: '{s+=$2} END{print s}') (0)"
done
rm -rf "$TMP"
grep -n 'select_\|theme\*\|icons' /root/magi-iso.sh | head -5
echo FATTO-GRUB-SELETTORE
