#!/bin/bash
# Maginat 0.1.4 - barra in alto: ogni icona (volume, luminosita, Bluetooth, batteria, widget) e' un ELEMENTO DEL PANNELLO a se':
# tasto destro > Sposta come l'orologio. Icone piatte stile MX. Sostituisce installa-barra-014b.sh.
# Da ROOT, fuori dalla chroot. Rilanciabile. Backup in /root/backup-barra-014. Ripristino: bash installa-barra-014c.sh ripristina
set -u
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
LFS=/mnt/lfs; OV=/root/magi-overlay; BK=/root/backup-barra-014
D=/home/alessandropisanu/Scaricati/Maginat/v0.1.4
T=/root/barra-tmp
mountpoint -q "$LFS" || mount -o loop /root/lfs.img "$LFS"
[ -d "$OV" ] || { echo "ERRORE: manca $OV"; exit 1; }
SRC=usr/share/maginat/src
PLG=usr/lib/xfce4/panel/plugins
DESK=usr/share/xfce4/panel/plugins
XML=etc/xdg/xfce4/panel/default.xml
AUTO=etc/xdg/autostart/maginat-tray.desktop
NOMI="volume luminosita bluetooth batteria widget"
SORGENTI="maginat-barra.h maginat-glifi.h maginat-barra-plugin.c maginat-battery-tray.c maginat-bluetooth-tray.c maginat-volume-tray.c maginat-lum-tray.c maginat-widget.c maginat-usb-tray.c maginat-icone-tray.c maginat-extra.h"
VECCHI="maginat-battery-tray.c maginat-bluetooth-tray.c maginat-volume-tray.c maginat-lum-tray.c maginat-widget.c"
compila() {
  local M="" d RC=0
  for d in dev proc sys; do mountpoint -q "$LFS/$d" || { mount --bind /$d "$LFS/$d" && M="$M $d"; }; done
  chroot "$LFS" /usr/bin/env -i PATH=/usr/bin:/usr/sbin:/bin:/sbin HOME=/root TERM=xterm bash -c 'bash /usr/share/maginat/src/build-maginat-barra.sh && bash /usr/share/maginat/src/build-maginat-tray.sh' || RC=1
  for d in $M; do umount "$LFS/$d"; done
  return $RC
}
togli_plugin() {  # $1 = radice
  local R=$1 n
  rm -f "$R/$PLG/libmaginat-barra.so" "$R/$DESK/maginat-barra.desktop"
  for n in $NOMI; do rm -f "$R/$PLG/libmaginat-$n.so" "$R/$DESK/maginat-$n.desktop"; done
}
if [ "${1:-}" = ripristina ]; then
  [ -d "$BK" ] || { echo "Niente da ripristinare (manca $BK)"; exit 1; }
  for R in "$LFS" "$OV"; do
    n=$(basename "$R")
    for f in $VECCHI; do [ -e "$BK/$n-$f" ] && cp -a "$BK/$n-$f" "$R/$SRC/$f"; done
    rm -f "$R/$SRC/maginat-barra.h" "$R/$SRC/maginat-glifi.h" "$R/$SRC/maginat-barra-plugin.c" "$R/$SRC/build-maginat-barra.sh" "$R/usr/bin/maginat-tray-avvio"
    togli_plugin "$R"
    [ -e "$BK/$n-default.xml" ] && cp -a "$BK/$n-default.xml" "$R/$XML"
    [ -e "$BK/$n-autostart" ] && cp -a "$BK/$n-autostart" "$R/$AUTO"
    [ -e "$BK/$n-tray" ] && cp -a "$BK/$n-tray" "$R/usr/bin/maginat-tray"
  done
  echo RIPRISTINATO "(riavvia la sessione per vedere la differenza)"; exit 0
fi
[ -f "$D/barra-014c.tar" ] || { echo "ERRORE: manca $D/barra-014c.tar"; exit 1; }
[ -f "$LFS/$XML" ] && [ -f "$LFS/$SRC/maginat-widget.c" ] || { echo "ERRORE: immagine non montata o incompleta"; exit 1; }
chroot "$LFS" /usr/bin/env -i PATH=/usr/bin:/bin pkg-config --exists libxfce4panel-2.0 gtk+-3.0 || { echo "ERRORE: nell'immagine mancano le librerie di sviluppo di libxfce4panel/gtk3"; exit 1; }
rm -rf "$T"; mkdir -p "$T" "$BK"; tar -xf "$D/barra-014c.tar" -C "$T"
# backup (solo la prima volta, quindi sempre lo stato originale prima della barra)
for R in "$LFS" "$OV"; do
  n=$(basename "$R")
  for f in $VECCHI; do [ -e "$BK/$n-$f" ] || { [ -e "$R/$SRC/$f" ] && cp -a "$R/$SRC/$f" "$BK/$n-$f"; }; done
  [ -e "$BK/$n-default.xml" ] || cp -a "$R/$XML" "$BK/$n-default.xml"
  [ -e "$BK/$n-autostart" ] || { [ -e "$R/$AUTO" ] && cp -a "$R/$AUTO" "$BK/$n-autostart"; }
  [ -e "$BK/$n-tray" ] || { [ -e "$R/usr/bin/maginat-tray" ] && cp -a "$R/usr/bin/maginat-tray" "$BK/$n-tray"; }
done
for R in "$LFS" "$OV"; do
  togli_plugin "$R"
  mkdir -p "$R/$SRC" "$R/$DESK" "$R/$PLG" "$R/usr/bin"
  for f in $SORGENTI; do install -m 644 "$T/$f" "$R/$SRC/$f"; done
  install -m 755 "$T/build-maginat-barra.sh" "$R/$SRC/build-maginat-barra.sh"
  for n in $NOMI; do install -m 644 "$T/maginat-$n.desktop" "$R/$DESK/maginat-$n.desktop"; done
  install -m 755 "$T/maginat-tray-avvio" "$R/usr/bin/maginat-tray-avvio"
  # default.xml: parte sempre dall'originale (backup), cosi' si puo' rilanciare
  [ -e "$BK/$(basename "$R")-default.xml" ] && cp -a "$BK/$(basename "$R")-default.xml" "$R/$XML"
done
# pannello in alto: cinque elementi dopo la zona di notifica (id 6): widget, Bluetooth, luminosita', volume, batteria
python3 - "$LFS/$XML" "$OV/$XML" <<'PY'
import sys,re
for p in sys.argv[1:]:
    s=open(p).read()
    if 'maginat-volume' in s:
        print("  default.xml gia' aggiornato:",p); continue
    for k in (27,28,29,30,31):
        if 'plugin-%d"'%k in s:
            print("ERRORE: plugin-%d gia' usato in %s"%(k,p)); sys.exit(1)
    i=s.index('name="plugin-ids"'); j=s.index('</property>',i)
    blocco=s[i:j]
    ids="".join('\n        <value type="int" value="%d" />'%k for k in (31,29,28,27,30))
    nuovo,n=re.subn(r'(<value type="int" value="6" />)',lambda m:m.group(1)+ids,blocco,count=1)
    if n!=1: print("ERRORE: id 6 (zona di notifica) non trovato in",p); sys.exit(1)
    s=s[:i]+nuovo+s[j:]
    k=s.index('<property name="plugin-25"')
    plug="".join('<property name="plugin-%d" type="string" value="maginat-%s" />\n    '%(a,b) for a,b in ((27,'volume'),(28,'luminosita'),(29,'bluetooth'),(30,'batteria'),(31,'widget')))
    s=s[:k]+plug+s[k:]
    open(p,'w').write(s); print("  default.xml aggiornato:",p)
PY
[ $? -eq 0 ] || { echo "ERRORE nel default.xml. Ripristino con: bash $0 ripristina"; exit 1; }
for R in "$LFS" "$OV"; do
  [ -f "$R/$AUTO" ] && sed -i 's|^Exec=.*|Exec=/usr/bin/maginat-tray-avvio|' "$R/$AUTO"
done
compila || { echo "ERRORE: compilazione fallita. Ripristino con: bash $0 ripristina"; exit 1; }
cp -a "$LFS/$PLG/libmaginat-barra.so" "$OV/$PLG/libmaginat-barra.so"
for n in $NOMI; do cp -a "$LFS/$PLG/libmaginat-$n.so" "$OV/$PLG/libmaginat-$n.so"; done
cp -a "$LFS/usr/bin/maginat-tray" "$OV/usr/bin/maginat-tray"
rm -rf "$T"
echo "== plugin: immagine $(stat -c %s $LFS/$PLG/libmaginat-barra.so) byte, overlay $(stat -c %s $OV/$PLG/libmaginat-barra.so) byte (devono essere uguali)"
ls -l "$LFS/$PLG"/libmaginat-*.so | awk '{print $9, $10, $11}'
grep -c 'maginat-volume' "$LFS/$XML" "$OV/$XML"
echo FATTO-BARRA
