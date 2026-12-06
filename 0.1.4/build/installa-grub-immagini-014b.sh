#!/bin/bash
# Maginat 0.1.4 - GRUB leggibile anche con il Secure Boot: titolo, aiuto e voci del menu disegnati come immagini (Lora e Poppins),
# solo la prima lettera maiuscola. Il GRUB firmato rifiuta i font caricati da disco, le immagini no.
# Da ROOT, FUORI dalla chroot. Rilanciabile. Backup: /root/backup-grub-immagini-014/ . Ripristino: bash installa-grub-immagini-014.sh ripristina
set -e
T=${T:-/home/alessandropisanu/Scaricati/Maginat/v0.1.4/grub-immagini-014b.tar}
B=/root/backup-grub-immagini-014
G=usr/share/maginat/grub
MOD=$G/grub.cfg.modello
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
mkdir -p "$B/immagine" "$B/overlay" "$B/root"
if [ "$1" = "ripristina" ]; then
  for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
    d=${n%%:*}; R=${n#*:}
    (cd "$B/$d" && find . -type f ! -name NUOVI.txt) | while read -r f; do cp -p "$B/$d/$f" "$R/$f"; done
    [ -f "$B/$d/NUOVI.txt" ] && while read -r f; do rm -f "$R/$f"; done < "$B/$d/NUOVI.txt"
  done
  for f in grub-lingua.cfg grub-principale.cfg magi-iso.sh; do [ -f "$B/root/$f" ] && cp -p "$B/root/$f" /root/$f; done
  echo RIPRISTINATO; exit 0
fi
[ -f "$T" ] || { echo "ERRORE: manca $T"; exit 1; }
for f in /root/grub-lingua.cfg /root/grub-principale.cfg /root/magi-iso.sh; do [ -f "$f" ] || { echo "ERRORE: manca $f"; exit 1; }; done
TMP=$(mktemp -d); tar -xf "$T" -C "$TMP"
LISTA=$(cd "$TMP" && find usr -type f)
for n in immagine:/mnt/lfs overlay:/root/magi-overlay; do
  d=${n%%:*}; R=${n#*:}
  if [ ! -f "$B/$d/NUOVI.txt" ]; then
    : > "$B/$d/NUOVI.txt"
    for f in $LISTA $MOD; do
      if [ -e "$R/$f" ]; then mkdir -p "$B/$d/$(dirname "$f")"; cp -p "$R/$f" "$B/$d/$f"; else echo "$f" >> "$B/$d/NUOVI.txt"; fi
    done
  fi
  (cd "$TMP" && tar -cf - usr) | tar -C "$R" -xpf - --no-same-owner
  # sistema installato: niente font da disco (il GRUB firmato li rifiuta), voci come immagini in inglese
  python3 - "$R/$MOD" <<'PY'
import sys, re
p = sys.argv[1]; s = open(p).read()
s = re.sub(r'^loadfont @B@/grub/fonts/maginat-menu-[a-z]+\.pf2\n', '', s, flags=re.M)
for c in ("maginat", "compat", "firmware"):
    s = s.replace("--class %s {" % c, "--class m-%s-en {" % c)
open(p, "w").write(s)
PY
  echo "== $d: $(echo "$LISTA" | wc -l) file; modello: loadfont $(grep -c 'maginat-menu-' "$R/$MOD") (deve essere 0), voci immagine $(grep -c 'class m-' "$R/$MOD") (deve essere 3)"
done
# live: menu lingua e principale
for f in grub-lingua.cfg grub-principale.cfg magi-iso.sh; do [ -f "$B/root/$f" ] || cp -p /root/$f "$B/root/$f"; done
python3 - <<'PY'
import re
p = "/root/grub-lingua.cfg"; s = open(p).read()
s = re.sub(r'^loadfont /boot/grub/fonts/maginat-menu-[a-z]+\.pf2\n', '', s, flags=re.M)
for l in ("en", "it", "es"):
    s = s.replace("--class lang-%s" % l, "--class l-%s" % l)
open(p, "w").write(s)
p = "/root/grub-principale.cfg"; s = open(p).read()
for c in ("maginat", "persist", "safegfx", "compat", "firmware"):
    s = s.replace("--class %s {" % c, '--class "m-%s-$maginat_lang" {' % c)
open(p, "w").write(s)
# magi-iso.sh: copia tutti gli sfondi (background*.jpg)
p = "/root/magi-iso.sh"; s = open(p).read()
vecchia = "/usr/share/maginat/grub/background.jpg "
if vecchia in s:
    s = s.replace(vecchia, "/usr/share/maginat/grub/background*.jpg "); print("  magi-iso.sh: sfondi aggiornati")
else:
    print("  magi-iso.sh: gia' a posto o riga diversa")
open(p, "w").write(s)
PY
bash -n /root/magi-iso.sh && echo "  sintassi magi-iso.sh OK"
echo "== grub-lingua.cfg: loadfont $(grep -c 'maginat-menu-' /root/grub-lingua.cfg) (0), classi l-: $(grep -c 'class l-' /root/grub-lingua.cfg) (3), background_image: $(grep -c background_image /root/grub-lingua.cfg) (0)"
echo "== grub-principale.cfg: voci immagine $(grep -c 'class \"m-' /root/grub-principale.cfg) (5)"
grep -n "themes/magi" /root/magi-iso.sh | head -3
rm -rf "$TMP"
echo FATTO-GRUB-IMMAGINI
