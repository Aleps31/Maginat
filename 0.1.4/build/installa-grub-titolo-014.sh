#!/bin/bash
# Maginat 0.1.4 - GRUB: titolo nella lingua scelta con carattere Liberation Serif Bold (stile Times), riga di aiuto, sfondo senza testo.
# Da ROOT, FUORI dalla chroot. Rilanciabile. Backup: /root/backup-grub-titolo-014/ . Ripristino: bash installa-grub-titolo-014.sh ripristina
set -e
T=${T:-/home/alessandropisanu/Scaricati/Maginat/v0.1.4/grub-titolo-014.tar}
B=/root/backup-grub-titolo-014
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
mkdir -p "$B/immagine" "$B/overlay" "$B/root"
MOD=usr/share/maginat/grub/grub.cfg.modello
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
[ -f /root/grub-lingua.cfg ] || { echo "ERRORE: manca /root/grub-lingua.cfg"; exit 1; }
TMP=$(mktemp -d); tar -xf "$T" -C "$TMP"
LISTA=$(cd "$TMP" && find usr -type f)
for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
  d=${n%%:*}; R=${n#*:}
  if [ ! -f "$B/$d/NUOVI.txt" ]; then
    : > "$B/$d/NUOVI.txt"
    for f in $LISTA $MOD; do
      if [ -e "$R/$f" ]; then mkdir -p "$B/$d/$(dirname "$f")"; cp -p "$R/$f" "$B/$d/$f"; else echo "$f" >> "$B/$d/NUOVI.txt"; fi
    done
  fi
  (cd "$TMP" && tar -cf - usr) | tar -C "$R" -xpf - --no-same-owner
  echo "== $d: $(echo "$LISTA" | wc -l) file"
  # sistema installato: carica i due font nuovi
  if [ -f "$R/$MOD" ] && ! grep -q "maginat-menu-t.pf2" "$R/$MOD"; then
    sed -i 's#^loadfont @B@/grub/fonts/maginat-menu-mr.pf2#&\nloadfont @B@/grub/fonts/maginat-menu-t.pf2\nloadfont @B@/grub/fonts/maginat-menu-h.pf2#' "$R/$MOD"
  fi
  echo "   loadfont nel modello: $(grep -c 'maginat-menu-[th].pf2' "$R/$MOD") (deve essere 2)"
done
# live: carica i due font nuovi
[ -f "$B/root/grub-lingua.cfg" ] || cp -p /root/grub-lingua.cfg "$B/root/grub-lingua.cfg"
if ! grep -q "maginat-menu-t.pf2" /root/grub-lingua.cfg; then
  sed -i 's#^loadfont /boot/grub/fonts/maginat-menu-mr.pf2#&\nloadfont /boot/grub/fonts/maginat-menu-t.pf2\nloadfont /boot/grub/fonts/maginat-menu-h.pf2#' /root/grub-lingua.cfg
fi
echo "== /root/grub-lingua.cfg: loadfont $(grep -c 'maginat-menu-[th].pf2' /root/grub-lingua.cfg) (deve essere 2); background_image: $(grep -c background_image /root/grub-lingua.cfg) (deve essere 0)"
rm -rf "$TMP"
echo FATTO-GRUB-TITOLO
