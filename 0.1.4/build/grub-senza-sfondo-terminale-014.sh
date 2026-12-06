#!/bin/bash
# Maginat 0.1.4 - toglie "background_image" dalla console di GRUB (causava un rettangolo scuro all'avvio): lo sfondo resta quello del tema.
# Da ROOT, FUORI dalla chroot. Rilanciabile. Backup: /root/backup-grub-sfondo-014/ . Ripristino: bash grub-senza-sfondo-terminale-014.sh ripristina
set -e
B=/root/backup-grub-sfondo-014
M=usr/share/maginat/grub/grub.cfg.modello
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
mkdir -p "$B/immagine" "$B/overlay" "$B/root"
if [ "$1" = "ripristina" ]; then
  [ -f "$B/root/grub-lingua.cfg" ] && cp -p "$B/root/grub-lingua.cfg" /root/grub-lingua.cfg
  [ -f "$B/immagine/modello" ] && cp -p "$B/immagine/modello" /mnt/lfs/$M
  [ -f "$B/overlay/modello" ] && cp -p "$B/overlay/modello" /root/magi-overlay/$M
  echo RIPRISTINATO; exit 0
fi
[ -f "$B/root/grub-lingua.cfg" ] || cp -p /root/grub-lingua.cfg "$B/root/grub-lingua.cfg"
sed -i '/^[[:space:]]*background_image[[:space:]]/d' /root/grub-lingua.cfg
echo "== /root/grub-lingua.cfg: righe background_image rimaste: $(grep -c '^[[:space:]]*background_image' /root/grub-lingua.cfg)"
for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
  d=${n%%:*}; R=${n#*:}; F=$R/$M
  [ -f "$F" ] || { echo "(salto $F)"; continue; }
  [ -f "$B/$d/modello" ] || cp -p "$F" "$B/$d/modello"
  sed -i '/^[[:space:]]*background_image[[:space:]]/d' "$F"
  echo "== $d modello: righe background_image rimaste: $(grep -c '^[[:space:]]*background_image' "$F")"
done
grep -n "theme\|background" /root/grub-lingua.cfg
echo FATTO-GRUB-SFONDO
