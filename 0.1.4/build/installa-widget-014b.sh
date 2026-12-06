#!/bin/bash
# Maginat 0.1.4 - widget senza pallini colorati, con icone, e "Collegamenti rapidi" ridisegnato. Da ROOT, fuori dalla chroot. Rilanciabile.
# Cambia SOLO il sorgente dei widget e ricompila maginat-tray (il Negozio non si tocca).
# Backup: /root/backup-widget-014b/   Ripristino: bash installa-widget-014b.sh ripristina
set -u
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
LFS=/mnt/lfs; OV=/root/magi-overlay; BK=/root/backup-widget-014b
S=${S:-/home/alessandropisanu/Scaricati/Maginat/v0.1.4/maginat-widget-014b.c}
mountpoint -q "$LFS" || mount -o loop /root/lfs.img "$LFS"
[ -d "$OV" ] || { echo "ERRORE: manca $OV"; exit 1; }
F_WID=usr/share/maginat/src/maginat-widget.c; F_TRAY=usr/bin/maginat-tray
compila() {
  local M="" d RC
  for d in dev proc sys; do mountpoint -q "$LFS/$d" || { mount --bind /$d "$LFS/$d" && M="$M $d"; }; done
  chroot "$LFS" /usr/bin/env -i PATH=/usr/bin:/usr/sbin:/bin:/sbin HOME=/root TERM=xterm bash /usr/share/maginat/src/build-maginat-tray.sh
  RC=$?
  for d in $M; do umount "$LFS/$d"; done
  return $RC
}
if [ "${1:-}" = ripristina ]; then
  for R in "$LFS" "$OV"; do
    n=$(basename "$R")
    [ -e "$BK/$n-widget.c" ] && cp -a "$BK/$n-widget.c" "$R/$F_WID"
    [ -e "$BK/$n-tray" ] && cp -a "$BK/$n-tray" "$R/$F_TRAY"
  done
  echo RIPRISTINATO "(riavvia i widget o il PC per vederli)"; exit 0
fi
[ -s "$S" ] || { echo "ERRORE: manca $S"; exit 1; }
mkdir -p "$BK"
for R in "$LFS" "$OV"; do
  n=$(basename "$R")
  [ -e "$BK/$n-widget.c" ] || cp -a "$R/$F_WID" "$BK/$n-widget.c"
  [ -e "$BK/$n-tray" ] || cp -a "$R/$F_TRAY" "$BK/$n-tray"
  cp "$S" "$R/$F_WID"
done
compila || { echo "ERRORE: compilazione fallita. Ripristino con: bash $0 ripristina"; exit 1; }
cp -a "$LFS/$F_TRAY" "$OV/$F_TRAY"
echo "== maginat-tray: immagine $(stat -c %s $LFS/$F_TRAY) byte, overlay $(stat -c %s $OV/$F_TRAY) byte (devono essere uguali)"
echo FATTO-WIDGET
