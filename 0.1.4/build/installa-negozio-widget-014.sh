#!/bin/bash
# Maginat 0.1.4 - nuova grafica: Negozio (schede) e widget del desktop. Da ROOT, fuori dalla chroot. Rilanciabile.
# Backup: /root/backup-negozio-widget-014/   Ripristino: bash installa-negozio-widget-014.sh ripristina
set -u
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
LFS=/mnt/lfs; OV=/root/magi-overlay; BK=/root/backup-negozio-widget-014
D=${D:-/home/alessandropisanu/Scaricati/Maginat/v0.1.4/lavoro/grafica-ui-014}
mountpoint -q "$LFS" || mount -o loop /root/lfs.img "$LFS"
[ -d "$OV" ] || { echo "ERRORE: manca $OV"; exit 1; }
F_NEG=usr/bin/maginat-negozio; F_WID=usr/share/maginat/src/maginat-widget.c; F_TRAY=usr/bin/maginat-tray; F_SVG=usr/bin/maginat-svg2png
if [ "${1:-}" = ripristina ]; then
  for f in $F_NEG $F_WID $F_TRAY $F_SVG; do
    for R in "$LFS" "$OV"; do n=$(basename "$R")-$(basename "$f"); [ -e "$BK/$n" ] && cp -a "$BK/$n" "$R/$f"; done
  done
  echo RIPRISTINATO; exit 0
fi
[ -s "$D/maginat-negozio-nuovo" ] && [ -s "$D/maginat-widget-nuovo.c" ] || { echo "ERRORE: mancano i file nuovi in $D"; exit 1; }
python3 -m py_compile "$D/maginat-negozio-nuovo" 2>/dev/null || { echo "ERRORE: il Negozio nuovo non compila"; exit 1; }
rm -rf "$D/__pycache__"
mkdir -p "$BK"
for R in "$LFS" "$OV"; do
  for f in $F_NEG $F_WID $F_TRAY $F_SVG; do
    n=$(basename "$R")-$(basename "$f")
    [ -e "$R/$f" ] && [ ! -e "$BK/$n" ] && cp -a "$R/$f" "$BK/$n"
  done
done
for R in "$LFS" "$OV"; do
  mkdir -p "$R/usr/share/maginat/src" "$R/usr/bin"
  cp "$D/maginat-negozio-nuovo" "$R/$F_NEG" && chmod 755 "$R/$F_NEG"
  cp "$D/maginat-widget-nuovo.c" "$R/$F_WID"
done
echo "  Negozio e sorgente widget copiati (immagine e overlay)"
# compila maginat-tray dentro la chroot
M=""
for d in dev proc sys; do mountpoint -q "$LFS/$d" || { mount --bind /$d "$LFS/$d" && M="$M $d"; }; done
chroot "$LFS" /usr/bin/env -i PATH=/usr/bin:/usr/sbin:/bin:/sbin HOME=/root TERM=xterm bash /usr/share/maginat/src/build-maginat-tray.sh
RC=$?
for d in $M; do umount "$LFS/$d"; done
[ $RC -eq 0 ] || { echo "ERRORE: compilazione fallita (codice $RC). Ripristino con: bash $0 ripristina"; exit 1; }
cp -a "$LFS/$F_TRAY" "$OV/$F_TRAY"; cp -a "$LFS/$F_SVG" "$OV/$F_SVG"
echo "== maginat-tray: immagine $(stat -c %s $LFS/$F_TRAY) byte, overlay $(stat -c %s $OV/$F_TRAY) byte (devono essere uguali)"
echo "== maginat-negozio: immagine $(stat -c %s $LFS/$F_NEG), overlay $(stat -c %s $OV/$F_NEG)"
echo FATTO-NEGOZIO-WIDGET
