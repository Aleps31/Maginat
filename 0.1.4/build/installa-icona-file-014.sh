#!/bin/bash
# Maginat 0.1.4 - nuova icona del gestore file (cartella blu senza sfondo): maginat-file in hicolor, 8 misure + SVG.
# Da ROOT, FUORI dalla chroot. Rilanciabile. Backup: /root/backup-icona-file-014.tar
set -e
TAR=/home/alessandropisanu/Scaricati/Maginat/v0.1.4/icona-file-014.tar
D=/mnt/lfs/usr/share/icons
O=/root/magi-overlay/usr/share/icons
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
[ -f "$TAR" ] || { echo "ERRORE: manca $TAR"; exit 1; }
[ -f "$D/hicolor/128x128/apps/maginat-file.png" ] || { echo "ERRORE: icona attuale non trovata nell'immagine"; exit 1; }
T=$(mktemp -d); tar -xf "$TAR" -C "$T"
N=$(find "$T" -name 'maginat-file.*' | wc -l); echo "file nuovi: $N"
[ "$N" -eq 9 ] || { echo "ERRORE: attesi 9 file"; exit 1; }
[ -f /root/backup-icona-file-014.tar ] || ( cd "$D" && find hicolor -name 'maginat-file.*' | tar -cf /root/backup-icona-file-014.tar -T - )
echo "backup: $(tar -tf /root/backup-icona-file-014.tar | wc -l) file in /root/backup-icona-file-014.tar"
for R in "$D" "$O"; do
  [ -d "$R/hicolor" ] || { echo "(salto $R: manca hicolor)"; continue; }
  echo "== $R"
  ( cd "$T/hicolor" && find . -name 'maginat-file.*' ) | while read f; do
    mkdir -p "$R/hicolor/$(dirname "$f")"; install -m 644 -o root -g root "$T/hicolor/$f" "$R/hicolor/$f"
  done
done
echo "== cache icone (immagine)"
if [ -f "$D/hicolor/icon-theme.cache" ] && command -v gtk-update-icon-cache >/dev/null; then
  gtk-update-icon-cache -f -t "$D/hicolor" && echo "cache rigenerata"
else echo "(cache non presente o strumento mancante: non serve)"; fi
echo "== controllo"
d=0; for f in $(cd "$T/hicolor" && find . -name 'maginat-file.*'); do cmp -s "$T/hicolor/$f" "$D/hicolor/$f" || d=$((d+1)); done; echo "immagine, file diversi: $d"
[ -d "$O/hicolor" ] && { d=0; for f in $(cd "$T/hicolor" && find . -name 'maginat-file.*'); do cmp -s "$T/hicolor/$f" "$O/hicolor/$f" || d=$((d+1)); done; echo "overlay, file diversi: $d"; }
rm -rf "$T"
echo FATTO-ICONA
