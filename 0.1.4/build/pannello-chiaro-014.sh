#!/bin/bash
# Maginat 0.1.4 - finestre del pannello (preferenze, conferme, manuale) chiare come le altre: dark-mode globale da true a false.
# Da ROOT, FUORI dalla chroot. Rilanciabile. Backup: /root/backup-pannello-chiaro-014/ . Ripristino: bash pannello-chiaro-014.sh ripristina
set -e
B=/root/backup-pannello-chiaro-014
P=etc/xdg/xfce4/panel/default.xml
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
mkdir -p "$B/immagine" "$B/overlay"
if [ "$1" = "ripristina" ]; then
  [ -f "$B/immagine/default.xml" ] && cp -p "$B/immagine/default.xml" /mnt/lfs/$P
  [ -f "$B/overlay/default.xml" ] && cp -p "$B/overlay/default.xml" /root/magi-overlay/$P
  echo RIPRISTINATO; exit 0
fi
for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
  d=${n%%:*}; R=${n#*:}; F=$R/$P
  [ -f "$F" ] || { echo "(salto $F: non esiste)"; continue; }
  [ -f "$B/$d/default.xml" ] || cp -p "$F" "$B/$d/default.xml"
  python3 - "$F" <<'PY'
import sys, re
p = sys.argv[1]; s = open(p).read()
# proprieta' globale: quella con 4 spazi di rientro (dentro "panels"), non quelle dei singoli pannelli
nuovo, n = re.subn(r'(?m)^(    <property name="dark-mode" type="bool" value=")true(" />)', r'\1false\2', s, count=1)
if n == 0:
    print("  nessuna modifica (gia' false?)")
else:
    open(p, "w").write(nuovo); print("  dark-mode globale -> false")
PY
  python3 -c "import xml.dom.minidom,sys; xml.dom.minidom.parse('$F')" && echo "  XML ok: $F"
  grep -n "dark-mode" "$F"
done
echo FATTO-PANNELLO-CHIARO
