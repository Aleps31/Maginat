#!/bin/bash
# Maginat 0.1.4 - icone per ogni tipo di file (359 tipi + categorie) e 3 icone nuove per Wi-Fi firmware, Wi-Fi driver (wl) e Lettore di impronte.
# Da ROOT, FUORI dalla chroot. Rilanciabile. Aggiunge file a hicolor (non cancella nulla) e cambia solo la riga Icon= di 3 voci di menu.
# Backup: /root/backup-icone-tipi-014/ (i 3 .desktop)
set -e
TAR=/home/alessandropisanu/Scaricati/Maginat/v0.1.4/icone-tipi-014.tar
D=/mnt/lfs/usr/share
O=/root/magi-overlay/usr/share
B=/root/backup-icone-tipi-014
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
[ -f "$TAR" ] || { echo "ERRORE: manca $TAR"; exit 1; }
T=$(mktemp -d); tar -xf "$TAR" -C "$T"
N=$(find "$T" -name '*.png' | wc -l); echo "PNG nuovi: $N"
[ "$N" -eq 2896 ] || { echo "ERRORE: attesi 2896 PNG"; exit 1; }
mkdir -p "$B"
echo "== sovrascritti? (nomi gia presenti in hicolor dell'immagine)"
( cd "$T/hicolor" && find . -name '*.png' ) | while read f; do [ -f "$D/icons/hicolor/$f" ] && echo "  gia presente: $f"; done | head -10
for R in "$D" "$O"; do
  [ -d "$R/icons/hicolor" ] || { echo "(salto $R: manca icons/hicolor)"; continue; }
  echo "== copio in $R/icons/hicolor"
  cp -r "$T/hicolor/." "$R/icons/hicolor/"
  find "$R/icons/hicolor" -path '*mimetypes*' -newer "$TAR" -o -name 'network-wireless-*-maginat.*' -o -name 'maginat-impronte.*' >/dev/null
done
echo "== menu: Icon= delle 3 voci"
for R in "$D" "$O"; do
  for pair in "maginat-b43-firmware.desktop:network-wireless-firmware-maginat" "maginat-wl-broadcom.desktop:network-wireless-driver-maginat" "maginat-impronte.desktop:maginat-impronte"; do
    f="${pair%%:*}"; ic="${pair##*:}"; p="$R/applications/$f"
    [ -f "$p" ] || { echo "  (manca $p)"; continue; }
    t=$([ "$R" = "$D" ] && echo immagine || echo overlay)
    [ -f "$B/$f.$t" ] || cp -p "$p" "$B/$f.$t"
    sed -i "s|^Icon=.*|Icon=$ic|" "$p"
    echo "  $t $f: $(grep '^Icon=' "$p")"
  done
done
echo "== cache icone (immagine)"
if [ -f "$D/icons/hicolor/icon-theme.cache" ] && command -v gtk-update-icon-cache >/dev/null; then
  gtk-update-icon-cache -f -t "$D/icons/hicolor" && echo "cache rigenerata"
else echo "(cache non presente o strumento mancante)"; fi
command -v update-desktop-database >/dev/null && update-desktop-database "$D/applications" 2>/dev/null || true
echo "== controllo"
d=0; for f in $(cd "$T/hicolor" && find . -name '*.png'); do cmp -s "$T/hicolor/$f" "$D/icons/hicolor/$f" || d=$((d+1)); done; echo "immagine, PNG diversi dal nuovo: $d"
[ -d "$O/icons/hicolor" ] && { d=0; for f in $(cd "$T/hicolor" && find . -name '*.png'); do cmp -s "$T/hicolor/$f" "$O/icons/hicolor/$f" || d=$((d+1)); done; echo "overlay, PNG diversi: $d"; }
du -sh "$D/icons/hicolor" | sed 's/^/dimensione hicolor: /'
rm -rf "$T"
echo FATTO-ICONE-TIPI
