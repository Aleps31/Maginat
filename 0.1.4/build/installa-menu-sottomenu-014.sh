#!/bin/bash
# Maginat 0.1.4 - menu: i sottomenu (tasto destro, Applicazioni...) identici al menu principale: scritte scure su fondo chiaro.
# Da ROOT, FUORI dalla chroot. Rilanciabile. Backup: /root/backup-menu-sottomenu-014/ . Ripristino: bash installa-menu-sottomenu-014.sh ripristina
set -e
B=/root/backup-menu-sottomenu-014
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
mkdir -p "$B/immagine" "$B/overlay"
if [ "$1" = "ripristina" ]; then
  for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
    d=${n%%:*}; R=${n#*:}
    (cd "$B/$d" && find . -type f) | while read -r f; do cp -p "$B/$d/$f" "$R/$f"; done
  done
  echo RIPRISTINATO; exit 0
fi
read -r -d '' BLOCCO <<'CSS' || true

/* maginat-menu-sub2: i sottomenu identici al menu principale (testo scuro su fondo chiaro; bianco solo sulla voce evidenziata) */
menu menuitem:not(:hover) label, menu menuitem:not(:hover) image, menu menuitem:not(:hover) arrow, menu menuitem:not(:hover) accelerator {
  color: #212b38;
}
menu menuitem:not(:hover):disabled label, menu menuitem:not(:hover):disabled accelerator {
  color: #8a95a5;
}
CSS
TOT=0
for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
  d=${n%%:*}; R=${n#*:}
  # tutti i gtk.css con le regole dei menu (e quello di sistema, anche se non le avesse)
  FILES=$( { echo "$R/etc/gtk-3.0/gtk.css"; grep -rl "maginat-menu-chiaro" "$R/etc" "$R/home" "$R/root" "$R/usr/share/maginat" 2>/dev/null; } | sort -u )
  for f in $FILES; do
    [ -f "$f" ] || continue
    rel=${f#$R/}
    if grep -q "maginat-menu-sub2" "$f"; then echo "  $d: $rel gia' a posto"; continue; fi
    [ -e "$B/$d/$rel" ] || { mkdir -p "$B/$d/$(dirname "$rel")"; cp -p "$f" "$B/$d/$rel"; }
    printf '%s\n' "$BLOCCO" >> "$f"
    echo "  $d: $rel aggiornato"; TOT=$((TOT+1))
  done
done
echo "== file aggiornati: $TOT"
echo "== script che generano il css (se compare qualcosa qui dimmelo):"
grep -l "maginat-menu-chiaro\|gtk-3.0/gtk.css" /mnt/lfs/usr/bin/* /mnt/lfs/usr/sbin/* 2>/dev/null | head || true
echo FATTO-MENU-SOTTOMENU
