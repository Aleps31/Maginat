#!/bin/bash
# Maginat 0.1.4 - Aggiorna Maginat, Maginat USB e Comandi Maginat: testi neri in Liberation Serif (stile Times New Roman); USB e Comandi piu' semplici
# Da ROOT, FUORI dalla chroot. Rilanciabile. Backup: /root/backup-serif-app-014/ . Ripristino: bash installa-serif-app-014.sh ripristina
set -e
T=${T:-/home/alessandropisanu/Scaricati/Maginat/v0.1.4/serif-app-014b.tar}
B=/root/backup-serif-app-014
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
MODIF="usr/share/maginat/maginat_ui.py usr/bin/maginat-aggiorna"
for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
  d=${n%%:*}; R=${n#*:}
  [ -d "$R" ] || { echo "ERRORE: manca $R"; exit 1; }
  if [ ! -f "$B/$d/NUOVI.txt" ]; then
    mkdir -p "$B/$d"; : > "$B/$d/NUOVI.txt"
    for f in $LISTA $MODIF; do
      if [ -e "$R/$f" ]; then mkdir -p "$B/$d/$(dirname "$f")"; cp -p "$R/$f" "$B/$d/$f"; else echo "$f" >> "$B/$d/NUOVI.txt"; fi
    done
  fi
  (cd "$TMP" && tar -cf - usr) | tar -C "$R" -xpf - --no-same-owner
  # in overlay maginat_ui.py e maginat-aggiorna possono non esistere: si copiano dall'immagine
  for f in $MODIF; do [ -e "$R/$f" ] || { mkdir -p "$R/$(dirname "$f")"; cp -p "/mnt/lfs/$f" "$R/$f"; }; done
  python3 "$TMP/patch_ui.py" "$R/usr/share/maginat/maginat_ui.py"
  A="$R/usr/bin/maginat-aggiorna"
  if ! grep -q stile_nero "$A"; then
    [ "$(grep -c '^from maginat_ui import \*$' "$A")" = 1 ] || { echo "ERRORE: riga 'from maginat_ui import *' non trovata in $A. Prime righe:"; head -8 "$A"; exit 1; }
    sed -i 's/^from maginat_ui import \*$/import maginat_ui\ngetattr(maginat_ui, "stile_nero", lambda: None)()  # Liberation Serif, testi neri\nfrom maginat_ui import */' "$A"
  fi
  python3 -c "import ast,sys; ast.parse(open(sys.argv[1]).read())" "$A"
  echo "== $d: $(echo "$LISTA" | wc -l) file; aggiorna: $(grep -c stile_nero "$A") (1); ui: $(grep -c 'def stile_nero' $R/usr/share/maginat/maginat_ui.py) (1)"
done
chroot /mnt/lfs /usr/bin/env -i PATH=/usr/bin:/bin:/usr/sbin bash -c 'fc-cache -f /usr/share/fonts/liberation-serif; fc-list | grep -c "Liberation Serif"; update-desktop-database /usr/share/applications 2>/dev/null; true'
rm -rf "$TMP"
echo FATTO-SERIF-APP
