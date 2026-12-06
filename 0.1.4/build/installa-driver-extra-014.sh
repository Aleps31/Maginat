#!/bin/bash
# Maginat 0.1.4 - altri driver di stampa: profili Foomatic (~4300 stampanti) + foo2zjs (HP LaserJet 1018/1020/P1102, Dell, Konica Minolta, Kyocera...).
# Da root, FUORI dalla chroot. Compila da solo dentro l'immagine (nessun passaggio a mano).
#   bash installa-driver-extra-014.sh              installa tutto
#   bash installa-driver-extra-014.sh controllo    verifica cosa c'e' nell'immagine
#   bash installa-driver-extra-014.sh ripristina   toglie Foomatic e foo2zjs
set -e
[ "$(id -u)" = 0 ] || { echo "Serve root"; exit 1; }
QUI="$(cd "$(dirname "$0")" && pwd)/stampanti-014"
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
OVL=/root/magi-overlay
IMG=/mnt/lfs
DEVMONT=0
if ! mountpoint -q $IMG/dev; then mount --bind /dev $IMG/dev && DEVMONT=1; fi
trap '[ $DEVMONT = 1 ] && umount $IMG/dev 2>/dev/null || true' EXIT
CH() { chroot $IMG /usr/bin/env -i PATH=/usr/bin:/bin:/usr/sbin:/sbin HOME=/root LANG=C bash -c "$1"; }
FM=usr/lib/cups/driver/foomatic-db-compressed-ppds
LICFM=usr/share/licenses/foomatic-db-compressed-ppds

controllo() {
  ok=1
  echo "--- strumenti nell'immagine"
  for f in usr/bin/foomatic-rip usr/lib/cups/filter/foomatic-rip usr/bin/gs usr/bin/python3 usr/bin/xz usr/bin/perl; do
    [ -e $IMG/$f ] && echo "ok     $f" || echo "manca  $f"
  done
  [ -e $IMG/usr/bin/foomatic-rip ] || [ -e $IMG/usr/lib/cups/filter/foomatic-rip ] || { echo "!! foomatic-rip manca: i driver Foomatic/foo2zjs non funzionerebbero"; ok=0; }
  [ -e $IMG/usr/bin/gs ] || { echo "!! gs manca"; ok=0; }
  echo "--- dispositivi Ghostscript"
  CH 'gs -h 2>/dev/null | tr " " "\n" | grep -c -E "^(pxlmono|pxlcolor|ljet4|pcl3|cdj550|pjl|lj4dith|pnmraw|ppmraw|pgmraw|cups|bitcmyk)$"' || true
  echo "--- Foomatic"
  if [ -x $IMG/$FM ]; then
    n=$(CH "python3 /$FM list 2>/dev/null | wc -l"); echo "profili Foomatic: $n"
    [ "${n:-0}" -gt 4000 ] || ok=0
  else echo "Foomatic non installato"; ok=0; fi
  echo "--- foo2zjs"
  for f in usr/bin/foo2zjs usr/bin/foo2zjs-wrapper usr/bin/foo2xqx usr/bin/foo2hp usr/sbin/getweb usr/lib/udev/hplj1000; do
    [ -e $IMG/$f ] && echo "ok     $f" || { echo "MANCA  $f"; ok=0; }
  done
  n=$(ls $IMG/usr/share/cups/model/foo2zjs 2>/dev/null | wc -l); echo "profili foo2zjs: $n"; [ "$n" -gt 90 ] || ok=0
  [ $ok = 1 ] && echo "FATTO-DRIVER-EXTRA-OK" || { echo "CONTROLLO-FALLITO"; return 1; }
}

case "$1" in
  controllo) controllo; exit $? ;;
  ripristina)
    for b in $IMG $OVL; do
      rm -f "$b/$FM"; rm -rf "$b/$LICFM"
    done
    rm -rf $IMG/usr/share/cups/model/foo2zjs $IMG/usr/share/foo2zjs $IMG/usr/share/foo2qpdl $IMG/usr/share/licenses/foo2zjs $IMG/usr/share/doc/foo2zjs
    rm -f $IMG/usr/bin/foo2* $IMG/usr/bin/*decode $IMG/usr/bin/arm2hpdl $IMG/usr/bin/usb_printerid $IMG/usr/bin/printer-profile $IMG/usr/sbin/getweb
    rm -f $IMG/usr/lib/udev/hplj* $IMG/usr/lib/udev/rules.d/85-hplj10xx.rules
    echo "RIPRISTINATO-DRIVER-EXTRA"; exit 0 ;;
esac

for f in foo2zjs-014.sh foo2zjs-20200505dfsg0-patched.tar.xz foomatic-db-compressed-ppds foomatic-copyright foomatic-db_20230202.orig.tar.xz foomatic-db_20230202-1.debian.tar.xz; do
  [ -f "$QUI/$f" ] || { echo "Manca $QUI/$f"; exit 1; }
done
bash -n "$QUI/foo2zjs-014.sh"

echo "== 1/4 profili Foomatic"
for b in $IMG $OVL; do
  install -d -m 755 "$b/usr/lib/cups/driver" "$b/$LICFM"
  install -m 755 -o root -g root "$QUI/foomatic-db-compressed-ppds" "$b/$FM"
  install -m 644 -o root -g root "$QUI/foomatic-copyright" "$b/$LICFM/copyright"
done
n=$(CH "python3 /$FM list 2>/dev/null | wc -l"); echo "profili Foomatic letti: $n"
[ "${n:-0}" -gt 4000 ] || { echo "ERRORE: il driver Foomatic non funziona nell'immagine (serve python3 con lzma)"; exit 1; }

echo "== 2/4 sorgenti nell'immagine"
mkdir -p $IMG/sources
cp -f "$QUI/foo2zjs-014.sh" "$QUI/foo2zjs-20200505dfsg0-patched.tar.xz" "$QUI/foomatic-db_20230202.orig.tar.xz" "$QUI/foomatic-db_20230202-1.debian.tar.xz" $IMG/sources/

echo "== 3/4 compilo foo2zjs nell'immagine (1-2 minuti)"
set +e
CH "bash /sources/foo2zjs-014.sh" > /root/foo2zjs-build.log 2>&1
r=$?
set -e
tail -n 12 /root/foo2zjs-build.log
if [ $r -ne 0 ] || ! grep -q FOO2ZJS-FINITO /root/foo2zjs-build.log; then
  echo "ERRORE nella compilazione: manda le ultime righe qui sopra (log completo: /root/foo2zjs-build.log)"; exit 1
fi

echo "== 4/4 controllo"
controllo
echo
echo "Firmware HP (solo LaserJet 1000/1005/1018/1020/P1005-P1008/P1505): non incluso, si scarica con 'getweb 1018' (root, con internet)."
echo "PROSSIMI PASSI: bash installa-doc-stampanti-014.sh  (se non l'hai ancora fatto), poi crea-pacchetto-base.sh --registra e magi-iso.sh"
