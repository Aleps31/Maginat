#!/bin/bash
# Maginat 0.1.4 - nuove finestre in stile Maginat (Negozio, Info, Lingua, Pulizia, Aggiornamenti, Benvenuto, password) + libreria grafica.
# Da ROOT, FUORI dalla chroot. Rilanciabile. Backup dei file sostituiti: /root/backup-grafica-014/{immagine,overlay}/
# Ripristino: bash installa-grafica-014.sh ripristina
set -e
T=${T:-/home/alessandropisanu/Scaricati/Maginat/v0.1.4/grafica-014.tar}
B=/root/backup-grafica-014
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
if [ "$1" = "ripristina" ]; then
  for d in immagine:/mnt/lfs overlay:/root/magi-overlay; do
    n=${d%%:*}; R=${d#*:}
    [ -d "$B/$n" ] || continue
    (cd "$B/$n" && find . -type f) | while read -r f; do cp -p "$B/$n/$f" "$R/$f"; done
    [ -f "$B/$n/NUOVI.txt" ] && while read -r f; do rm -f "$R/$f"; done < "$B/$n/NUOVI.txt"
  done
  echo RIPRISTINATO; exit 0
fi
[ -f "$T" ] || { echo "ERRORE: manca $T"; exit 1; }
LISTA=$(tar -tf "$T" | grep -v '/$')
for d in immagine:/mnt/lfs overlay:/root/magi-overlay; do
  n=${d%%:*}; R=${d#*:}
  [ -d "$R" ] || { echo "(salto $R)"; continue; }
  mkdir -p "$B/$n"; : > "$B/$n/NUOVI.txt.tmp"
  for f in $LISTA; do
    if [ -e "$R/$f" ]; then
      [ -e "$B/$n/$f" ] || { mkdir -p "$B/$n/$(dirname "$f")"; cp -p "$R/$f" "$B/$n/$f"; }
    else
      echo "$f" >> "$B/$n/NUOVI.txt.tmp"
    fi
  done
  [ -f "$B/$n/NUOVI.txt" ] || cp "$B/$n/NUOVI.txt.tmp" "$B/$n/NUOVI.txt"; rm -f "$B/$n/NUOVI.txt.tmp"
  tar -C "$R" -xpf "$T" --no-same-owner
  echo "== $n: installati $(echo "$LISTA" | wc -l) file"
done
for R in /mnt/lfs /root/magi-overlay; do
  for f in usr/bin/maginat-negozio usr/bin/maginat-info usr/bin/maginat-lingua usr/bin/maginat-pulizia usr/bin/maginat-aggiorna usr/bin/maginat-benvenuto usr/bin/maginat-askpass usr/share/maginat/maginat_ui.py; do
    [ -f "$R/$f" ] && python3 -m py_compile "$R/$f" 2>/dev/null && echo "  sintassi OK: $f" || echo "  ATTENZIONE: $f"
    rm -rf "$R/$(dirname $f)/__pycache__"
  done
  break
done
find /mnt/lfs/usr/share/maginat /root/magi-overlay/usr/share/maginat -name '__pycache__' -prune -exec rm -rf {} + 2>/dev/null || true
chroot /mnt/lfs /usr/bin/python3 -c "import tkinter; print('Tkinter nel sistema: OK', tkinter.TkVersion)" 2>&1 | tail -1
echo FATTO-GRAFICA
