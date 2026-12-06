#!/bin/bash
# Maginat 0.1.4 - stampanti: (1) finestra Stampanti con scelta del driver (USB e stampanti senza IPP), (2) driver Epson ESC/P-R. Da root, FUORI dalla chroot.
#   bash installa-stampanti-014.sh              installa la finestra e prepara la compilazione Epson
#   bash installa-stampanti-014.sh controllo    dopo la chroot: verifica che i driver Epson siano nell'immagine
#   bash installa-stampanti-014.sh ripristina   torna alla finestra Stampanti di prima
set -e
[ "$(id -u)" = 0 ] || { echo "Serve root"; exit 1; }
QUI="$(cd "$(dirname "$0")" && pwd)/stampanti-014"
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
OVL=/root/magi-overlay
BK=/root/backup-stampanti-014
F=usr/bin/maginat-stampanti
I=usr/share/maginat/i18n.sh
case "$1" in
  ripristina)
    [ -d "$BK" ] || { echo "Nessun backup in $BK"; exit 1; }
    for n in img ovl; do b=/mnt/lfs; [ $n = ovl ] && b=$OVL; cp -a "$BK/$n/$F" "$b/$F"; cp -a "$BK/$n/$I" "$b/$I"; done
    echo "RIPRISTINATO-STAMPANTI"; exit 0 ;;
  controllo)
    ok=1
    for f in usr/lib/cups/filter/epson-escpr usr/lib/cups/filter/epson-escpr-wrapper usr/lib/libescpr.so.1; do
      [ -e /mnt/lfs/$f ] && echo "ok  $f" || { echo "MANCA  $f"; ok=0; }
    done
    n=$(ls /mnt/lfs/usr/share/cups/model/epson-inkjet-printer-escpr 2>/dev/null | wc -l); echo "driver Epson: $n"
    [ "$n" -gt 500 ] || ok=0
    grep -q "scegli_driver" /mnt/lfs/$F && echo "ok  finestra Stampanti nuova" || { echo "MANCA finestra nuova"; ok=0; }
    [ $ok = 1 ] && echo "FATTO-STAMPANTI-OK" || { echo "CONTROLLO-FALLITO"; exit 1; } ; exit 0 ;;
esac
for f in maginat-stampanti epson-escpr-014.sh epson-inkjet-printer-escpr_1.7.17.orig.tar.gz; do
  [ -f "$QUI/$f" ] || { echo "Manca $QUI/$f"; exit 1; }
done
bash -n "$QUI/maginat-stampanti"
# traduzioni nuove (inserite prima della funzione t())
python3 - "$QUI" <<'PY'
import sys
q=sys.argv[1]
IT={"Printer":"Stampante","Driver":"Driver","Show all drivers":"Mostra tutti i driver",
 "Choose the driver for your printer (the first one is usually the best)":"Scegli il driver della stampante (di solito il primo è il migliore)",
 "All drivers (type to search)":"Tutti i driver (scrivi per cercare)"}
ES={"Printer":"Impresora","Driver":"Controlador","Show all drivers":"Mostrar todos los controladores",
 "Choose the driver for your printer (the first one is usually the best)":"Elige el controlador de tu impresora (normalmente el primero es el mejor)",
 "All drivers (type to search)":"Todos los controladores (escribe para buscar)"}
out=["# --- stampanti 0.1.4: scelta driver"]
for k,v in IT.items(): out.append("IT['%s']=\"%s\""%(k,v))
for k,v in ES.items(): out.append("ES['%s']=\"%s\""%(k,v))
open(q+"/i18n-stampanti.txt","w").write("\n".join(out)+"\n")
PY
for base in /mnt/lfs "$OVL"; do
  n=$([ "$base" = /mnt/lfs ] && echo img || echo ovl)
  for x in "$F" "$I"; do
    [ -f "$base/$x" ] || { echo "Manca $base/$x"; exit 1; }
    mkdir -p "$BK/$n/$(dirname "$x")"; [ -e "$BK/$n/$x" ] || cp -a "$base/$x" "$BK/$n/$x"
  done
  install -m 755 -o root -g root "$QUI/maginat-stampanti" "$base/$F"
  if ! grep -q "stampanti 0.1.4: scelta driver" "$base/$I"; then
    python3 - "$base/$I" "$QUI/i18n-stampanti.txt" <<'PY'
import sys
p,n=sys.argv[1:3]
s=open(p).read(); add=open(n).read()
i=s.index("\nt() {")
open(p,"w").write(s[:i+1]+add+s[i+1:])
PY
  fi
  bash -n "$base/$I"
done
cmp "$QUI/maginat-stampanti" /mnt/lfs/$F && cmp "$QUI/maginat-stampanti" "$OVL/$F"
# sorgenti Epson e script di compilazione dentro la chroot
mkdir -p /mnt/lfs/sources
cp -f "$QUI/epson-inkjet-printer-escpr_1.7.17.orig.tar.gz" "$QUI/epson-escpr-014.sh" /mnt/lfs/sources/
echo
echo "FATTO-STAMPANTI-FINESTRA (backup in $BK, ripristino: bash $0 ripristina)"
echo
echo "PROSSIMO PASSO (driver Epson):"
echo "  bash /root/lfs-entra.sh"
echo "  bash /sources/epson-escpr-014.sh        # deve finire con EPSON-FINITO"
echo "  exit"
echo "  bash /root/lfs-esci.sh"
echo "  bash $0 controllo"
