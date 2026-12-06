#!/bin/bash
# Maginat 0.1.4 - widget senza pallini colorati, con icone; "Collegamenti rapidi" ridisegnato con programmi utili; date in Times New Roman (Liberation Serif) nere. Da ROOT, fuori dalla chroot. Rilanciabile.
# Cambia SOLO il sorgente dei widget e ricompila maginat-tray (il Negozio non si tocca).
# Backup: /root/backup-widget-014c/   Ripristino: bash installa-widget-014c.sh ripristina
set -u
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
LFS=/mnt/lfs; OV=/root/magi-overlay; BK=/root/backup-widget-014c
S=${S:-/home/alessandropisanu/Scaricati/Maginat/v0.1.4/maginat-widget-014c.c}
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
# font per le date: serve un Times New Roman o equivalente (Liberation Serif, stessa misura, licenza OFL)
if ! chroot "$LFS" /usr/bin/env -i PATH=/usr/bin:/bin fc-list 2>/dev/null | grep -qi 'liberation serif\|times new roman\|tinos'; then
  H=/usr/share/fonts/truetype/liberation
  if [ -f $H/LiberationSerif-Regular.ttf ] && [ -f $H/LiberationSerif-Bold.ttf ]; then
    for R in "$LFS" "$OV"; do
      mkdir -p "$R/usr/share/fonts/liberation"
      cp -p $H/LiberationSerif-Regular.ttf $H/LiberationSerif-Bold.ttf "$R/usr/share/fonts/liberation/"
    done
    chroot "$LFS" /usr/bin/env -i PATH=/usr/bin:/bin fc-cache -f /usr/share/fonts 2>/dev/null
    echo "  font Liberation Serif aggiunto all'immagine"
  else
    echo "  ATTENZIONE: nessun font Times-like nell'immagine e non lo trovo sul PC ($H): le date useranno DejaVu Serif"
  fi
else
  echo "  font serif gia' presente nell'immagine"
fi
compila || { echo "ERRORE: compilazione fallita. Ripristino con: bash $0 ripristina"; exit 1; }
cp -a "$LFS/$F_TRAY" "$OV/$F_TRAY"
echo "== maginat-tray: immagine $(stat -c %s $LFS/$F_TRAY) byte, overlay $(stat -c %s $OV/$F_TRAY) byte (devono essere uguali)"
echo FATTO-WIDGET
