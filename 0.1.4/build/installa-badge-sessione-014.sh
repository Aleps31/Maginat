#!/bin/bash
# Icona della sessione nella schermata di blocco: logo Maginat (M) al posto del badge XFCE
set -u
LFS=/mnt/lfs; OV=/root/magi-overlay
SVG=${SVG:-/home/alessandropisanu/Scaricati/Maginat/v0.1.4/badge-sessione-014.svg}
REL=usr/share/icons/hicolor/scalable/places/xfce_badge-symbolic.svg
BK=/root/backup-badge-014
mountpoint -q "$LFS" || mount -o loop /root/lfs.img "$LFS"
[ -s "$SVG" ] || { echo "ERRORE: manca $SVG"; exit 1; }
[ -d "$OV" ] || { echo "ERRORE: manca $OV"; exit 1; }
if [ "${1:-}" = ripristina ]; then
  cp -a "$BK/img.svg" "$LFS/$REL" && cp -a "$BK/ov.svg" "$OV/$REL" 2>/dev/null || rm -f "$OV/$REL"
  echo RIPRISTINATO; exit 0
fi
mkdir -p "$BK"
[ -e "$BK/img.svg" ] || cp -a "$LFS/$REL" "$BK/img.svg"
[ -e "$BK/ov.svg" ] || { [ -e "$OV/$REL" ] && cp -a "$OV/$REL" "$BK/ov.svg"; }
mkdir -p "$OV/$(dirname "$REL")"
cp "$SVG" "$LFS/$REL" && cp "$SVG" "$OV/$REL" || { echo ERRORE-COPIA; exit 1; }
chmod 644 "$LFS/$REL" "$OV/$REL"
C=$LFS/usr/share/icons/hicolor/icon-theme.cache
if [ -e "$C" ]; then
  if command -v gtk-update-icon-cache >/dev/null; then
    gtk-update-icon-cache -f -t "$LFS/usr/share/icons/hicolor" && cp -a "$C" "$OV/usr/share/icons/hicolor/icon-theme.cache" 2>/dev/null
    echo "  cache icone hicolor aggiornata"
  else
    echo "  ATTENZIONE: gtk-update-icon-cache non trovato (cache non aggiornata)"
  fi
else
  echo "  nessuna cache icone hicolor (ok)"
fi
echo "  immagine: $(ls -l "$LFS/$REL" | awk '{print $5}') byte; overlay: $(ls -l "$OV/$REL" | awk '{print $5}') byte (devono essere uguali)"
echo FATTO-BADGE-SESSIONE
