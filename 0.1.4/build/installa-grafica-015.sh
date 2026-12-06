#!/bin/bash
# Grafica 0.1.4 rifatta: Comandi e Maginat USB arrotondati, barra dell'installazione piu' moderna. Da root.
#   bash installa-grafica-015.sh              installa
#   bash installa-grafica-015.sh ripristina   torna ai file di prima
set -e
[ "$(id -u)" = 0 ] || { echo "Serve root"; exit 1; }
QUI="$(cd "$(dirname "$0")" && pwd)/nuovo"
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
OVL=/root/magi-overlay
BK=/root/backup-grafica-015
FILE=(usr/share/maginat/maginat_ui.py usr/bin/maginat-usb usr/bin/maginat-comandi usr/share/maginat/gtk-inst/gtk-3.0/gtk.css)
if [ "$1" = ripristina ]; then
  [ -d "$BK" ] || { echo "Nessun backup in $BK"; exit 1; }
  for base in /mnt/lfs "$OVL"; do
    n=$([ "$base" = /mnt/lfs ] && echo img || echo ovl)
    for f in "${FILE[@]}"; do [ -f "$BK/$n/$f" ] && cp -a "$BK/$n/$f" "$base/$f"; done
  done
  echo "RIPRISTINATO-GRAFICA"; exit 0
fi
for f in maginat_ui.py maginat-usb maginat-comandi gtk.css; do [ -f "$QUI/$f" ] || { echo "Manca $QUI/$f"; exit 1; }; done
python3 -m py_compile "$QUI/maginat_ui.py" "$QUI/maginat-usb" "$QUI/maginat-comandi"
rm -rf "$QUI/__pycache__"
for base in /mnt/lfs "$OVL"; do
  n=$([ "$base" = /mnt/lfs ] && echo img || echo ovl)
  for f in "${FILE[@]}"; do
    [ -f "$base/$f" ] || { echo "Manca $base/$f"; exit 1; }
    mkdir -p "$BK/$n/$(dirname "$f")"; [ -e "$BK/$n/$f" ] || cp -a "$base/$f" "$BK/$n/$f"
  done
  install -m 644 -o root -g root "$QUI/maginat_ui.py" "$base/usr/share/maginat/maginat_ui.py"
  install -m 755 -o root -g root "$QUI/maginat-usb" "$base/usr/bin/maginat-usb"
  install -m 755 -o root -g root "$QUI/maginat-comandi" "$base/usr/bin/maginat-comandi"
  install -m 644 -o root -g root "$QUI/gtk.css" "$base/usr/share/maginat/gtk-inst/gtk-3.0/gtk.css"
  rm -rf "$base/usr/share/maginat/__pycache__"
done
for f in maginat_ui.py maginat-usb maginat-comandi gtk.css; do :; done
cmp "$QUI/maginat-usb" /mnt/lfs/usr/bin/maginat-usb && cmp "$QUI/maginat-comandi" "$OVL/usr/bin/maginat-comandi" && cmp "$QUI/gtk.css" "$OVL/usr/share/maginat/gtk-inst/gtk-3.0/gtk.css"
grep -c "def campo_testo" /mnt/lfs/usr/share/maginat/maginat_ui.py "$OVL/usr/share/maginat/maginat_ui.py"
echo "FATTO-GRAFICA (backup in $BK, ripristino: bash $0 ripristina)"
