#!/bin/bash
# Maginat 0.1.4 - GRUB: tra la scelta della lingua e il menu principale resta lo sfondo invece del nero (background_image prima di "set theme").
# Da ROOT, fuori dalla chroot. Rilanciabile. Ripristino: bash grub-transizione-014.sh ripristina   (usa le copie /root/*.prima-transizione)
set -e
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
L=/root/grub-lingua.cfg; P=/root/grub-principale.cfg
for f in $L $P; do [ -f "$f" ] || { echo "ERRORE: manca $f"; exit 1; }; done
if [ "$1" = ripristina ]; then
  for f in $L $P; do [ -f $f.prima-transizione ] && cp -p $f.prima-transizione $f; done
  echo RIPRISTINATO; exit 0
fi
for f in $L $P; do [ -f $f.prima-transizione ] || cp -p $f $f.prima-transizione; done
python3 - <<'PY'
import re, sys
def patch(p, riga, marcatore):
    s = open(p).read()
    if marcatore in s:
        print("  %s: gia' a posto" % p); return
    m = re.search(r'^[ \t]*(?:if .*?; then )?set theme=', s, flags=re.M)
    if not m:
        sys.exit("ERRORE: in %s non trovo la riga 'set theme='" % p)
    # inserisce prima della riga che contiene il primo "set theme="
    ini = s.rfind("\n", 0, m.start()) + 1
    s = s[:ini] + riga + "\n" + s[ini:]
    open(p, "w").write(s)
    print("  %s: aggiunto lo sfondo di transizione" % p)
patch("/root/grub-lingua.cfg",
      "background_image /boot/grub/themes/magi/background-lingua.jpg  # maginat-transizione",
      "maginat-transizione")
patch("/root/grub-principale.cfg",
      'if [ "$maginat_lang" = it ]; then background_image /boot/grub/themes/magi/background-it.jpg; elif [ "$maginat_lang" = es ]; then background_image /boot/grub/themes/magi/background-es.jpg; else background_image /boot/grub/themes/magi/background.jpg; fi  # maginat-transizione',
      "maginat-transizione")
PY
echo "== righe aggiunte:"; grep -n 'maginat-transizione' $L $P | cut -c1-150
echo FATTO-TRANSIZIONE
