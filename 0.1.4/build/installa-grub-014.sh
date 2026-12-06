#!/bin/bash
# Maginat 0.1.4 - nuovo menu di GRUB (pillole, icone, font, sfondo "Welcome to Maginat 0.1.4"), per la ISO live e per il sistema installato.
# Da ROOT, FUORI dalla chroot. Rilanciabile. Backup: /root/backup-grub-014/ . Ripristino: bash installa-grub-014.sh ripristina
set -e
T=${T:-/home/alessandropisanu/Scaricati/Maginat/v0.1.4/grub-014.tar}
B=/root/backup-grub-014
G=usr/share/maginat/grub
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
mkdir -p "$B/immagine" "$B/overlay" "$B/root"
if [ "$1" = "ripristina" ]; then
  for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
    d=${n%%:*}; R=${n#*:}
    (cd "$B/$d" && find . -type f) | while read -r f; do cp -p "$B/$d/$f" "$R/$f"; done
    [ -f "$B/$d/NUOVI.txt" ] && while read -r f; do rm -rf "$R/$f"; done < "$B/$d/NUOVI.txt"
  done
  for f in grub-lingua.cfg grub-principale.cfg magi-iso.sh; do [ -f "$B/root/$f" ] && cp -p "$B/root/$f" /root/$f; done
  echo RIPRISTINATO; exit 0
fi
[ -f "$T" ] || { echo "ERRORE: manca $T"; exit 1; }
TMP=$(mktemp -d); tar -xf "$T" -C "$TMP"
LISTA=$(cd "$TMP" && find usr -type f)
# 1. file del tema nell'immagine e nell'overlay (con backup)
for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
  d=${n%%:*}; R=${n#*:}
  : > "$B/$d/NUOVI.txt.tmp"
  for f in $LISTA; do
    if [ -e "$R/$f" ]; then [ -e "$B/$d/$f" ] || { mkdir -p "$B/$d/$(dirname "$f")"; cp -p "$R/$f" "$B/$d/$f"; }
    else echo "$f" >> "$B/$d/NUOVI.txt.tmp"; fi
  done
  [ -f "$B/$d/NUOVI.txt" ] || cp "$B/$d/NUOVI.txt.tmp" "$B/$d/NUOVI.txt"; rm -f "$B/$d/NUOVI.txt.tmp"
  mkdir -p "$R/$G"
  (cd "$TMP" && tar -cf - usr) | tar -C "$R" -xpf - --no-same-owner
  echo "== $d: $(echo "$LISTA" | wc -l) file del tema"
done
# 2. menu della live (lingua + principale)
for f in grub-lingua.cfg grub-principale.cfg; do
  [ -f "$B/root/$f" ] || cp -p /root/$f "$B/root/$f"
  cp "$TMP/cfg/$f" /root/$f
  echo "== /root/$f aggiornato"
done
# 3. magi-iso.sh: copia anche pillole, icone, font e i temi delle tre lingue
[ -f "$B/root/magi-iso.sh" ] || cp -p /root/magi-iso.sh "$B/root/magi-iso.sh"
python3 - <<'PY'
p = "/root/magi-iso.sh"
s = open(p).read()
vecchia = 'cp "$LFS"/usr/share/maginat/grub/background.jpg "$LFS"/usr/share/maginat/grub/theme.txt "$LFS"/usr/share/maginat/grub/select_*.png "$WORK/iso/boot/grub/themes/magi/"'
nuova = ('cp -r "$LFS"/usr/share/maginat/grub/background.jpg "$LFS"/usr/share/maginat/grub/theme*.txt "$LFS"/usr/share/maginat/grub/select_*.png "$LFS"/usr/share/maginat/grub/item_*.png "$LFS"/usr/share/maginat/grub/icons "$WORK/iso/boot/grub/themes/magi/"\n'
         'cp "$LFS"/usr/share/maginat/grub/maginat-menu-*.pf2 "$WORK/iso/boot/grub/fonts/"')
if "maginat-menu-*.pf2" in s:
    print("  magi-iso.sh: gia' aggiornato")
else:
    assert vecchia in s, "riga del tema non trovata in magi-iso.sh"
    open(p, "w").write(s.replace(vecchia, nuova)); print("  magi-iso.sh: aggiornato")
PY
bash -n /root/magi-iso.sh && echo "  sintassi magi-iso.sh OK"
# 4. installatore: copia anche pillole, icone e font nel disco
for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
  d=${n%%:*}; R=${n#*:}; F=$R/usr/bin/maginat-installa
  [ -f "$F" ] || { echo "(salto $F)"; continue; }
  [ -f "$B/$d/usr/bin/maginat-installa" ] || { mkdir -p "$B/$d/usr/bin"; cp -p "$F" "$B/$d/usr/bin/maginat-installa"; }
  python3 - "$F" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
ancora = 'cp /usr/share/maginat/grub/unicode.pf2 $T/boot/grub/fonts/unicode.pf2'
nuove = ancora + '\ncp -r /usr/share/maginat/grub/item_*.png /usr/share/maginat/grub/icons $T/boot/grub/themes/maginat/\ncp /usr/share/maginat/grub/maginat-menu-*.pf2 $T/boot/grub/fonts/'
if "maginat-menu-*.pf2" in s:
    print("  installatore: gia' aggiornato")
else:
    assert s.count(ancora) == 1, "riga unicode.pf2 non trovata nell'installatore"
    open(p, "w").write(s.replace(ancora, nuove)); print("  installatore: aggiornato")
PY
  bash -n "$F" && echo "  sintassi installatore ($d) OK"
done
rm -rf "$TMP"
echo "== controllo"; grep -c "0.1.3" /root/grub-principale.cfg | sed 's/^/  occorrenze di 0.1.3 in grub-principale.cfg: /'
ls /mnt/lfs/$G | tr '\n' ' '; echo
echo FATTO-GRUB
