#!/bin/bash
# Maginat 0.1.4 - GRUB: riduce lo schermo nero tra la scelta della lingua e il menu principale.
#  1) all'avvio GRUB legge subito tutte le immagini del tema (cosi' al passaggio sono gia' in memoria)
#  2) tolta la riga "background_image" del menu principale aggiunta dalla transizione (decodificava lo sfondo due volte senza servire)
# Da ROOT, fuori dalla chroot. Rilanciabile. Ripristino: bash grub-minimo-014.sh ripristina (usa /root/*.prima-minimo)
set -e
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
L=/root/grub-lingua.cfg; P=/root/grub-principale.cfg
for f in $L $P; do [ -f "$f" ] || { echo "ERRORE: manca $f"; exit 1; }; done
if [ "${1:-}" = ripristina ]; then
  for f in $L $P; do [ -f $f.prima-minimo ] && cp -p $f.prima-minimo $f; done
  echo RIPRISTINATO; exit 0
fi
for f in $L $P; do [ -f $f.prima-minimo ] || cp -p $f $f.prima-minimo; done
python3 - <<'PY'
L="/root/grub-lingua.cfg"; P="/root/grub-principale.cfg"
PRE='''# maginat-precarica
insmod cmp
for f in /boot/grub/themes/magi/*.txt /boot/grub/themes/magi/*.jpg /boot/grub/themes/magi/*.png /boot/grub/themes/magi/icons/*.png; do cmp "$f" "$f"; done
'''
s=open(L).read()
if "maginat-precarica" in s: print("  lingua: precarica gia' presente")
else:
    open(L,"w").write(PRE+s); print("  lingua: aggiunta la precarica delle immagini")
r=open(P).read().split("\n")
n=[l for l in r if "maginat-transizione" not in l]
if len(n)==len(r): print("  principale: nessuna riga di transizione da togliere")
else:
    open(P,"w").write("\n".join(n)); print("  principale: tolte %d righe di transizione"%(len(r)-len(n)))
PY
echo "== inizio di $L:"; head -5 $L | cut -c1-160
echo "== righe 'maginat-transizione' rimaste in $P (0 in menu principale):"; grep -c 'maginat-transizione' $P || true
echo FATTO-GRUB-MINIMO
