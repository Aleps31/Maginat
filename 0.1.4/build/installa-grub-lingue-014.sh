#!/bin/bash
# Maginat 0.1.4 - menu lingua di GRUB con bandiere, nomi in maiuscolo e testo piu' grande.
# Da ROOT, FUORI dalla chroot. Rilanciabile. Backup: /root/backup-grub-lingue-014/ . Ripristino: bash installa-grub-lingue-014.sh ripristina
set -e
T=${T:-/home/alessandropisanu/Scaricati/Maginat/v0.1.4/grub-lingue-014.tar}
B=/root/backup-grub-lingue-014
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
mkdir -p "$B/immagine" "$B/overlay" "$B/root"
if [ "$1" = "ripristina" ]; then
  for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
    d=${n%%:*}; R=${n#*:}
    (cd "$B/$d" && find . -type f ! -name NUOVI.txt) | while read -r f; do cp -p "$B/$d/$f" "$R/$f"; done
    [ -f "$B/$d/NUOVI.txt" ] && while read -r f; do rm -f "$R/$f"; done < "$B/$d/NUOVI.txt"
  done
  [ -f "$B/root/grub-lingua.cfg" ] && cp -p "$B/root/grub-lingua.cfg" /root/grub-lingua.cfg
  echo RIPRISTINATO; exit 0
fi
[ -f "$T" ] || { echo "ERRORE: manca $T"; exit 1; }
TMP=$(mktemp -d); tar -xf "$T" -C "$TMP"
LISTA=$(cd "$TMP" && find usr -type f)
for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
  d=${n%%:*}; R=${n#*:}
  if [ ! -f "$B/$d/NUOVI.txt" ]; then
    : > "$B/$d/NUOVI.txt"
    for f in $LISTA; do
      if [ -e "$R/$f" ]; then mkdir -p "$B/$d/$(dirname "$f")"; cp -p "$R/$f" "$B/$d/$f"; else echo "$f" >> "$B/$d/NUOVI.txt"; fi
    done
  fi
  (cd "$TMP" && tar -cf - usr) | tar -C "$R" -xpf - --no-same-owner
  echo "== $d: $(echo "$LISTA" | wc -l) file"
done
[ -f "$B/root/grub-lingua.cfg" ] || cp -p /root/grub-lingua.cfg "$B/root/grub-lingua.cfg"
cp "$TMP/cfg/grub-lingua.cfg" /root/grub-lingua.cfg
echo "== /root/grub-lingua.cfg aggiornato"
grep -c "maginat-menu-\*.pf2" /root/magi-iso.sh | sed 's/^/  magi-iso.sh copia i font (deve essere 1): /'
grep -E 'menuentry|set theme' /root/grub-lingua.cfg
rm -rf "$TMP"
echo FATTO-GRUB-LINGUE
