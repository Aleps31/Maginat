#!/bin/bash
# Maginat 0.1.4 - 1) icone PNG (il sistema non legge gli SVG): badge sessione, collegamento URL, impostazioni scrivania, ordina
#                 2) sottomenu al terzo/quarto livello: scritte scure su fondo chiaro
# Da ROOT, fuori dalla chroot. Rilanciabile. Ripristino icone: bash installa-correzioni-014.sh ripristina
set -u
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
T=${T:-/home/alessandropisanu/Scaricati/Maginat/v0.1.4/correzioni-png-014.tar}
LFS=/mnt/lfs; OV=/root/magi-overlay; H=usr/share/icons/hicolor; BK=/root/backup-correzioni-014
[ -d "$OV" ] || { echo "ERRORE: manca $OV"; exit 1; }
SVG_BADGE=$H/scalable/places/xfce_badge-symbolic.svg
SVG_EXTRA="$H/scalable/actions/insert-link.svg $H/scalable/actions/view-sort-ascending.svg $H/scalable/apps/preferences-desktop-wallpaper.svg"
if [ "${1:-}" = ripristina ]; then
  for R in "$LFS" "$OV"; do
    [ -e "$BK/$(basename $R)-badge.svg" ] && cp -a "$BK/$(basename $R)-badge.svg" "$R/$SVG_BADGE"
  done
  echo "RIPRISTINATO (badge originale; i PNG nuovi restano, sono innocui)"; exit 0
fi
[ -s "$T" ] || { echo "ERRORE: manca $T"; exit 1; }
mkdir -p "$BK"
for R in "$LFS" "$OV"; do
  n=$(basename "$R")
  [ -e "$R/$SVG_BADGE" ] && [ ! -e "$BK/$n-badge.svg" ] && cp -a "$R/$SVG_BADGE" "$BK/$n-badge.svg"
  tar --no-overwrite-dir -xf "$T" -C "$R" || { echo "ERRORE-TAR"; exit 1; }
  rm -f "$R/$SVG_BADGE"
  for f in $SVG_EXTRA; do rm -f "$R/$f"; done
done
C=$LFS/$H/icon-theme.cache
if [ -e "$C" ]; then
  gtk-update-icon-cache -f -t "$LFS/$H" && cp -a "$C" "$OV/$H/icon-theme.cache" && echo "  cache icone hicolor aggiornata"
fi
echo "== icone: PNG immagine $(ls $LFS/$H/*/places/xfce_badge-symbolic.png | wc -l)/6 badge, $(ls $LFS/$H/*/actions/insert-link.png | wc -l)/6 link; overlay $(ls $OV/$H/*/places/xfce_badge-symbolic.png | wc -l)/6, $(ls $OV/$H/*/actions/insert-link.png | wc -l)/6; svg badge rimasto: $(ls $LFS/$SVG_BADGE 2>/dev/null | wc -l) (deve essere 0)"

# --- CSS sottomenu livello 3 e 4
read -r -d '' BLOCCO <<'CSS' || true

/* maginat-menu-sub3: terzo e quarto livello dei sottomenu (scuro su chiaro, bianco solo sulla voce evidenziata) */
menu menuitem:hover menu menuitem:hover menu menuitem:not(:hover) label, menu menuitem:hover menu menuitem:hover menu menuitem:not(:hover) image, menu menuitem:hover menu menuitem:hover menu menuitem:not(:hover) arrow, menu menuitem:hover menu menuitem:hover menu menuitem:not(:hover) accelerator {
  color: #212b38;
}
menu menuitem:hover menu menuitem:hover menu menuitem:not(:hover):disabled label, menu menuitem:hover menu menuitem:hover menu menuitem:not(:hover):disabled accelerator {
  color: #8a95a5;
}
menu menuitem:hover menu menuitem:hover menu menuitem:hover menu menuitem:not(:hover) label, menu menuitem:hover menu menuitem:hover menu menuitem:hover menu menuitem:not(:hover) image, menu menuitem:hover menu menuitem:hover menu menuitem:hover menu menuitem:not(:hover) arrow, menu menuitem:hover menu menuitem:hover menu menuitem:hover menu menuitem:not(:hover) accelerator {
  color: #212b38;
}
CSS
B=/root/backup-menu-sottomenu-014; TOT=0
for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
  d=${n%%:*}; R=${n#*:}
  FILES=$( { echo "$R/etc/gtk-3.0/gtk.css"; grep -rl "maginat-menu-sub2" "$R/etc" "$R/home" "$R/root" 2>/dev/null; } | sort -u )
  for f in $FILES; do
    [ -f "$f" ] || continue
    if grep -q "maginat-menu-sub3" "$f"; then echo "  $d: ${f#$R/} gia' a posto"; continue; fi
    printf '%s\n' "$BLOCCO" >> "$f"; TOT=$((TOT+1))
  done
done
echo "== css aggiornati: $TOT (devono essere 14)"
echo FATTO-CORREZIONI
