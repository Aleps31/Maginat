#!/bin/bash
# Maginat 0.1.4 - completa il dock stondato: GTK legge gtk.css dalla cartella dell'UTENTE, quindi il blocco va anche li.
# Da ROOT, FUORI dalla chroot. Rilanciabile. Backup: /root/backup-dock-014/
set -e
M=/mnt/lfs
O=/root/magi-overlay
B=/root/backup-dock-014
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
mkdir -p "$B"
cat > /tmp/dock-css.py <<'PY'
import re, sys
f = sys.argv[1]
c = open(f).read()
c = re.sub(r'\n?/\* dock-stondato-inizio \*/.*?/\* dock-stondato-fine \*/\n?', '\n', c, flags=re.S)
c = c.rstrip("\n") + """

/* dock-stondato-inizio */
#XfcePanelWindow.panel-2 {
  border: 8px solid transparent;
  background-clip: padding-box;
  border-radius: 22px;
}
/* dock-stondato-fine */
"""
open(f, "w").write(c)
PY
N=0
for R in "$M" "$O"; do
  for f in home/utente/.config/gtk-3.0/gtk.css root/.config/gtk-3.0/gtk.css etc/skel/.config/gtk-3.0/gtk.css; do
    [ -f "$R/$f" ] || continue
    n=$(echo "$R/$f" | tr / _)
    [ -f "$B/$n" ] || cp -p "$R/$f" "$B/$n"
    python3 /tmp/dock-css.py "$R/$f"; N=$((N+1)); echo "aggiornato: $R/$f"
  done
done
rm -f /tmp/dock-css.py
echo "== controllo (blocchi per file)"
grep -c 'dock-stondato-inizio' $M/etc/gtk-3.0/gtk.css $M/home/utente/.config/gtk-3.0/gtk.css $M/root/.config/gtk-3.0/gtk.css $O/home/utente/.config/gtk-3.0/gtk.css $O/root/.config/gtk-3.0/gtk.css 2>&1 | sed 's/^/  /'
echo "file aggiornati: $N"
echo FATTO-DOCK2
