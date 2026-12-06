#!/bin/bash
# Nasconde "Lettore di impronte" dal menu (il file resta, solo NoDisplay=true). "ripristina" lo rimostra.
set -e
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
for R in /mnt/lfs /root/magi-overlay; do
  F=$R/usr/share/applications/maginat-impronte.desktop
  [ -f "$F" ] || { echo "(manca $F: salto)"; continue; }
  sed -i '/^NoDisplay=/d' "$F"
  if [ "$1" = ripristina ]; then echo "$F: visibile"; else sed -i '/^\[Desktop Entry\]/a NoDisplay=true' "$F"; echo "$F: nascosto"; fi
done
chroot /mnt/lfs /usr/bin/env -i PATH=/usr/bin:/bin:/usr/sbin update-desktop-database /usr/share/applications 2>/dev/null || true
grep -H NoDisplay /mnt/lfs/usr/share/applications/maginat-impronte.desktop || true
echo FATTO-IMPRONTE
