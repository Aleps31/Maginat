#!/bin/bash
# Maginat 0.1.4 - menu di avvio del sistema INSTALLATO nella lingua scelta + icona "kernel precedente".
# Da ROOT, fuori dalla chroot. Rilanciabile. Backup: /root/backup-menu-lingua-014/ . Ripristino: bash installa-menu-lingua-014.sh ripristina
set -u
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
T=${T:-/home/alessandropisanu/Scaricati/Maginat/v0.1.4/grub-prev-014.tar}
BK=/root/backup-menu-lingua-014
FILES="usr/share/maginat/grub/grub.cfg.modello usr/bin/maginat-installa"
if [ "${1:-}" = ripristina ]; then
  for d in immagine:/mnt/lfs overlay:/root/magi-overlay; do
    n=${d%%:*}; R=${d#*:}
    for f in $FILES; do [ -e "$BK/$n/$f" ] && cp -p "$BK/$n/$f" "$R/$f"; done
  done
  echo RIPRISTINATO; exit 0
fi
[ -s "$T" ] || { echo "ERRORE: manca $T"; exit 1; }
for d in immagine:/mnt/lfs overlay:/root/magi-overlay; do
  n=${d%%:*}; R=${d#*:}
  [ -d "$R" ] || { echo "ERRORE: manca $R"; exit 1; }
  for f in $FILES; do
    [ -f "$R/$f" ] || { echo "  $n: manca $f (salto)"; continue; }
    [ -e "$BK/$n/$f" ] || { mkdir -p "$BK/$n/$(dirname "$f")"; cp -p "$R/$f" "$BK/$n/$f"; }
  done
  tar --no-overwrite-dir -xf "$T" -C "$R" || { echo ERRORE-TAR; exit 1; }
  M=$R/usr/share/maginat/grub/grub.cfg.modello
  if [ -f "$M" ]; then
    sed -i 's/m-maginat-en/m-maginat-@L@/; s/m-compat-en/m-compat-@L@/; s/m-firmware-en/m-firmware-@L@/; s#themes/maginat/theme\.txt#themes/maginat/@TH@#' "$M"
    echo "== $n modello: @L@ $(grep -c '@L@' "$M") (3), @TH@ $(grep -c '@TH@' "$M") (1), icone prev $(ls "$R"/usr/share/maginat/grub/icons/m-prev-*.png | wc -l) (3)"
  fi
  I=$R/usr/bin/maginat-installa
  if [ -f "$I" ]; then
    python3 - "$I" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
if "GL=en; TH=theme.txt" in s:
    print("  installatore gia' a posto"); sys.exit(0)
old = """cp /usr/share/maginat/grub/background.jpg /usr/share/maginat/grub/theme.txt /usr/share/maginat/grub/select_*.png $T/boot/grub/themes/maginat/
cp /usr/share/maginat/grub/unicode.pf2 $T/boot/grub/fonts/unicode.pf2
cp -r /usr/share/maginat/grub/item_*.png /usr/share/maginat/grub/icons $T/boot/grub/themes/maginat/
cp /usr/share/maginat/grub/maginat-menu-*.pf2 $T/boot/grub/fonts/
"""
new = """cp /usr/share/maginat/grub/background*.jpg /usr/share/maginat/grub/theme*.txt /usr/share/maginat/grub/select_*.png $T/boot/grub/themes/maginat/
cp /usr/share/maginat/grub/unicode.pf2 $T/boot/grub/fonts/unicode.pf2
cp -r /usr/share/maginat/grub/item_*.png /usr/share/maginat/grub/icons $T/boot/grub/themes/maginat/
GL=en; TH=theme.txt
if [ -f /usr/share/maginat/grub/theme-$ML.txt ] && [ -f /usr/share/maginat/grub/icons/m-maginat-$ML.png ]; then GL=$ML; TH=theme-$ML.txt; fi
"""
assert s.count(old) == 1, "blocco GRUB non trovato"
s = s.replace(old, new)
old2 = 's|@IN@|$IN|g" /usr/share/maginat/grub/grub.cfg.modello'
assert s.count(old2) == 1, "riga sed non trovata"
s = s.replace(old2, 's|@IN@|$IN|g; s|@L@|$GL|g; s|@TH@|$TH|g" /usr/share/maginat/grub/grub.cfg.modello')
open(p, "w").write(s)
print("  installatore aggiornato")
PY
    bash -n "$I" && echo "  sintassi installatore OK ($n)"
  fi
done
echo FATTO-MENU-LINGUA
