#!/bin/bash
# Maginat 0.1.4 - icone per i tipi di file RARI: 623 tipi in piu (un'icona con la sigla dell'estensione per ogni tipo del database MIME).
# Da ROOT, FUORI dalla chroot. Rilanciabile. Aggiunge soltanto file a hicolor (non cancella ne sovrascrive icone di altri).
set -e
TAR=/home/alessandropisanu/Scaricati/Maginat/v0.1.4/icone-tipi-extra-014.tar
D=/mnt/lfs/usr/share/icons/hicolor
O=/root/magi-overlay/usr/share/icons/hicolor
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
[ -f "$TAR" ] || { echo "ERRORE: manca $TAR"; exit 1; }
T=$(mktemp -d); tar -xf "$TAR" -C "$T"
N=$(find "$T" -name '*.png' | wc -l); echo "PNG nuovi: $N"
[ "$N" -eq 4984 ] || { echo "ERRORE: attesi 4984 PNG"; exit 1; }
for R in "$D" "$O"; do
  [ -d "$R" ] || { echo "(salto $R: manca)"; continue; }
  echo "== copio in $R"; cp -r "$T/hicolor/." "$R/"
done
echo "== cache icone (immagine)"
if [ -f "$D/icon-theme.cache" ] && command -v gtk-update-icon-cache >/dev/null; then gtk-update-icon-cache -f -t "$D" && echo "cache rigenerata"; else echo "(cache non presente o strumento mancante)"; fi
echo "== controllo"
d=0; for f in $(cd "$T/hicolor" && find . -name '*.png'); do cmp -s "$T/hicolor/$f" "$D/$f" || d=$((d+1)); done; echo "immagine, PNG diversi dal nuovo: $d"
[ -d "$O" ] && { d=0; for f in $(cd "$T/hicolor" && find . -name '*.png'); do cmp -s "$T/hicolor/$f" "$O/$f" || d=$((d+1)); done; echo "overlay, PNG diversi: $d"; }
du -sh "$D" | sed 's/^/dimensione hicolor: /'
rm -rf "$T"
echo FATTO-ICONE-EXTRA
