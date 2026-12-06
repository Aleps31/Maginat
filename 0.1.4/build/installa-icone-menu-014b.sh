#!/bin/bash
# Icone mancanti nel menu del desktop: Crea collegamento URL, Impostazioni della scrivania, Ordina
set -u
LFS=/mnt/lfs; OV=/root/magi-overlay
D=${D:-/home/alessandropisanu/Scaricati/Maginat/v0.1.4/icone-menu-014}
H=usr/share/icons/hicolor
BK=/root/backup-icone-menu-014
mountpoint -q "$LFS" || mount -o loop /root/lfs.img "$LFS"
[ -d "$OV" ] || { echo "ERRORE: manca $OV"; exit 1; }
for f in insert-link view-sort-ascending preferences-desktop-wallpaper; do [ -s "$D/$f.svg" ] || { echo "ERRORE: manca $D/$f.svg"; exit 1; }; done
IDX=$LFS/$H/index.theme
grep -q '^\[scalable/actions\]' "$IDX" && grep -q '^\[scalable/apps\]' "$IDX" || { echo "ERRORE: hicolor senza scalable/actions o scalable/apps"; exit 1; }
if [ "${1:-}" = ripristina ]; then
  for f in insert-link view-sort-ascending; do rm -f "$LFS/$H/scalable/actions/$f.svg" "$OV/$H/scalable/actions/$f.svg"; done
  rm -f "$LFS/$H/scalable/apps/preferences-desktop-wallpaper.svg" "$OV/$H/scalable/apps/preferences-desktop-wallpaper.svg"
  echo RIPRISTINATO; exit 0
fi
mkdir -p "$BK"; ls "$LFS/$H/scalable/actions/" "$LFS/$H/scalable/apps/" > "$BK/elenco-prima.txt" 2>&1
for R in "$LFS" "$OV"; do
  mkdir -p "$R/$H/scalable/actions" "$R/$H/scalable/apps"
  cp "$D/insert-link.svg" "$D/view-sort-ascending.svg" "$R/$H/scalable/actions/"
  cp "$D/preferences-desktop-wallpaper.svg" "$R/$H/scalable/apps/"
done
C=$LFS/$H/icon-theme.cache
if [ -e "$C" ]; then
  gtk-update-icon-cache -f -t "$LFS/$H" && cp -a "$C" "$OV/$H/icon-theme.cache" && echo "  cache icone hicolor aggiornata"
else echo "  nessuna cache icone hicolor (ok)"; fi
echo "  immagine: $(ls $LFS/$H/scalable/actions/insert-link.svg $LFS/$H/scalable/actions/view-sort-ascending.svg $LFS/$H/scalable/apps/preferences-desktop-wallpaper.svg | wc -l)/3  overlay: $(ls $OV/$H/scalable/actions/insert-link.svg $OV/$H/scalable/actions/view-sort-ascending.svg $OV/$H/scalable/apps/preferences-desktop-wallpaper.svg | wc -l)/3"
echo FATTO-ICONE-MENU
