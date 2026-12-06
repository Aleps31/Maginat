#!/bin/bash
# Maginat 0.1.4 - toglie il doppione "Shotcut" dal Negozio (restava solo quello della riga 7). Da ROOT, FUORI dalla chroot. Rilanciabile.
# Backup: /root/backup-negozio-014/maginat-negozio.prima-doppione.{immagine,overlay}
set -e
F=usr/bin/maginat-negozio
B=/root/backup-negozio-014
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
mkdir -p "$B"
cat > /tmp/negozio-doppione.py <<'PY'
import re, sys
f = sys.argv[1]
righe = open(f).read().split("\n")
tot = sum(r.count("org.shotcut.Shotcut") for r in righe)
if tot == 1:
    print("  gia a posto (Shotcut una volta sola)"); sys.exit(0)
if tot != 2:
    sys.exit("ERRORE: Shotcut compare %d volte, mi fermo" % tot)
fatto = False
for i in range(len(righe) - 1, -1, -1):          # tolgo l'ULTIMA occorrenza (quella aggiunta dopo)
    if "org.shotcut.Shotcut" in righe[i]:
        nuova, n = re.subn(r'[ ]?Shotcut org\.shotcut\.Shotcut', '', righe[i], count=1)
        if n != 1:
            sys.exit("ERRORE: formato inatteso alla riga %d: %s" % (i + 1, righe[i][-120:]))
        print("  riga %d prima: ...%s" % (i + 1, righe[i][-90:]))
        print("  riga %d dopo:  ...%s" % (i + 1, nuova[-90:]))
        righe[i] = nuova; fatto = True
        break
assert fatto
open(f, "w").write("\n".join(righe))
PY
for R in /mnt/lfs /root/magi-overlay; do
  [ -f "$R/$F" ] || { echo "(salto $R: manca il file)"; continue; }
  t=$([ "$R" = /mnt/lfs ] && echo immagine || echo overlay)
  [ -f "$B/maginat-negozio.prima-doppione.$t" ] || cp -p "$R/$F" "$B/maginat-negozio.prima-doppione.$t"
  echo "== $t"; python3 /tmp/negozio-doppione.py "$R/$F"
  bash -n "$R/$F" && echo "  sintassi OK"
  echo "  Shotcut: $(grep -o 'org.shotcut.Shotcut' "$R/$F" | wc -l) volta/e"
done
rm -f /tmp/negozio-doppione.py
echo FATTO-DOPPIONE
