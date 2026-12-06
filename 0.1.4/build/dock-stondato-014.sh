#!/bin/bash
# Maginat 0.1.4 - dock in basso "a pillola": angoli stondati, staccato dai bordi, semitrasparente (come nella foto).
# Da ROOT, FUORI dalla chroot. Rilanciabile. Backup: /root/backup-dock-014/ . Per tornare indietro: bash dock-stondato-014.sh ripristina
#  - pannello 2: altezza 48 -> 64 (8 px trasparenti attorno), sfondo con alpha 0,80
#  - gtk.css di sistema: blocco "dock-stondato" (bordo trasparente + angoli 22 px) SOLO per il pannello 2 (#XfcePanelWindow.panel-2)
#  - xfwm4: compositore ACCESO (serve per trasparenza e angoli) e senza ombra rettangolare ai pannelli
set -e
M=/mnt/lfs
O=/root/magi-overlay
B=/root/backup-dock-014
F_PAN=etc/xdg/xfce4/panel/default.xml
F_WM=etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml
F_CSS=etc/gtk-3.0/gtk.css
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
mkdir -p "$B"
for f in "$F_PAN" "$F_WM" "$F_CSS"; do
  [ -f "$M/$f" ] || { echo "ERRORE: manca $M/$f"; exit 1; }
  n=$(echo "$f" | tr / _)
  [ -f "$B/$n.immagine" ] || cp -p "$M/$f" "$B/$n.immagine"
  [ -f "$O/$f" ] && { [ -f "$B/$n.overlay" ] || cp -p "$O/$f" "$B/$n.overlay"; }
done
if [ "$1" = "ripristina" ]; then
  for f in "$F_PAN" "$F_WM" "$F_CSS"; do
    n=$(echo "$f" | tr / _)
    cp -p "$B/$n.immagine" "$M/$f"
    [ -f "$B/$n.overlay" ] && cp -p "$B/$n.overlay" "$O/$f"
  done
  echo "RIPRISTINATO (immagine e overlay)"; exit 0
fi
echo "== regole esistenti che toccano il pannello (per controllo):"
grep -n -i "XfcePanel\|xfce4-panel\|panel-" "$M/$F_CSS" "$M/root/.config/gtk-3.0/gtk.css" "$M/home/utente/.config/gtk-3.0/gtk.css" 2>/dev/null | head -20 || true
cat > /tmp/dock-modifica.py <<'PY'
import re, sys
f_pan, f_wm, f_css = sys.argv[1:4]
# --- pannello 2: size 64, alpha 0.80
s = open(f_pan).read()
m = re.search(r'(<property name="panel-2" type="empty">)(.*?)(\n    </property>\n)', s, re.S)
if not m:
    sys.exit("ERRORE: blocco panel-2 non trovato in " + f_pan)
blk = m.group(2)
blk, n1 = re.subn(r'(<property name="size" type="uint" value=")\d+(")', r'\g<1>64\2', blk, count=1)
# l'ultimo valore dell'array background-rgba e l'alpha
def alpha(mm):
    vals = re.findall(r'<value type="double" value="[^"]*" />', mm.group(2))
    assert len(vals) == 4, "background-rgba non ha 4 valori"
    vals[3] = '<value type="double" value="0.80" />'
    out = mm.group(1)
    for v in vals:
        out += "\n        " + v
    return out + mm.group(3)
blk, n2 = re.subn(r'(<property name="background-rgba" type="array">)(.*?)(\n      </property>)', alpha, blk, count=1, flags=re.S)
if n1 != 1 or n2 != 1:
    sys.exit("ERRORE: size o background-rgba non trovati nel pannello 2")
s = s[:m.start(2)] + blk + s[m.end(2):]
open(f_pan, "w").write(s)
# --- xfwm4: compositore acceso, niente ombra ai pannelli
w = open(f_wm).read()
w, a = re.subn(r'(name="use_compositing" type="bool" value=")[a-z]+(")', r'\1true\2', w)
if a != 1:
    sys.exit("ERRORE: use_compositing non trovato in " + f_wm)
if 'name="show_dock_shadow"' in w:
    w = re.sub(r'(name="show_dock_shadow" type="bool" value=")[a-z]+(")', r'\1false\2', w)
else:
    w = re.sub(r'(<property name="use_compositing" type="bool" value="true"\s*/>)', r'\1\n    <property name="show_dock_shadow" type="bool" value="false"/>', w, count=1)
open(f_wm, "w").write(w)
# --- gtk.css: blocco idempotente
c = open(f_css).read()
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
open(f_css, "w").write(c)
print("modificato:", f_pan, f_wm, f_css)
PY
for R in "$M" "$O"; do
  if [ -f "$R/$F_PAN" ] && [ -f "$R/$F_WM" ] && [ -f "$R/$F_CSS" ]; then
    echo "== $R"; python3 /tmp/dock-modifica.py "$R/$F_PAN" "$R/$F_WM" "$R/$F_CSS"
  else echo "(salto $R: mancano alcuni file)"; fi
done
echo "== controllo"
for R in "$M" "$O"; do
  [ -f "$R/$F_PAN" ] || continue
  echo "-- $R"
  grep -A12 'name="panel-2"' "$R/$F_PAN" | grep -E 'name="size"|value="0.80"'
  grep -E 'use_compositing|show_dock_shadow' "$R/$F_WM"
  grep -c 'dock-stondato-inizio' "$R/$F_CSS" | sed 's/^/blocchi css: /'
done
python3 - <<'PY'
import xml.dom.minidom, sys
for f in ("/mnt/lfs/etc/xdg/xfce4/panel/default.xml", "/mnt/lfs/etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml"):
    xml.dom.minidom.parse(f); print("XML valido:", f.split("/")[-1])
PY
rm -f /tmp/dock-modifica.py
echo FATTO-DOCK
