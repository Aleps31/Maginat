#!/bin/bash
# Maginat 0.1.4 - installa la nuova grafica dei giochi: fiches, croupier, sfondo (230 PNG) + modulo maginat_carte.py (bottoni, targhe, animazioni).
# Da ROOT, FUORI dalla chroot. Rilanciabile. Backup: /root/backup-tavolo-014.tar (PNG) e /root/backup-tavolo-014/ (modulo).
set -e
CART=/home/alessandropisanu/Scaricati/Maginat/v0.1.4
TAR=$CART/tavolo-014.tar
PY=$CART/maginat_carte-014.py
D=/mnt/lfs/usr/share/maginat/giochi
O=/root/magi-overlay/usr/share/maginat/giochi
M=/mnt/lfs/usr/share/maginat/maginat_carte.py
OM=/root/magi-overlay/usr/share/maginat/maginat_carte.py
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
for f in "$TAR" "$PY" "$M"; do [ -f "$f" ] || { echo "ERRORE: manca $f"; exit 1; }; done
[ -d "$D" ] || { echo "ERRORE: manca $D"; exit 1; }
python3 -m py_compile "$PY" && echo "modulo nuovo: sintassi OK"
T=$(mktemp -d); tar -xf "$TAR" -C "$T"
N=$(ls "$T" | wc -l); echo "PNG nuovi: $N"
[ "$N" -eq 230 ] || { echo "ERRORE: attesi 230 file"; exit 1; }
ls "$D" | grep -E '^(bg|ch|dl)-' | sort > "$T.vecchi"; ls "$T" | sort > "$T.nuovi"
cmp -s "$T.vecchi" "$T.nuovi" || { echo "ERRORE: i nomi sono diversi, non tocco nulla:"; diff "$T.vecchi" "$T.nuovi" | head; exit 1; }
echo "nomi uguali (230)"
mkdir -p /root/backup-tavolo-014
[ -f /root/backup-tavolo-014.tar ] || ( cd "$D" && tar -cf /root/backup-tavolo-014.tar bg-*.png ch-*.png dl-*.png )
[ -f /root/backup-tavolo-014/maginat_carte.py.immagine ] || cp -p "$M" /root/backup-tavolo-014/maginat_carte.py.immagine
[ -f "$OM" ] && { [ -f /root/backup-tavolo-014/maginat_carte.py.overlay ] || cp -p "$OM" /root/backup-tavolo-014/maginat_carte.py.overlay; }
echo "backup: $(ls -l /root/backup-tavolo-014.tar | awk '{print $5}') byte (PNG) + modulo in /root/backup-tavolo-014/"
echo "== installo nell'immagine"
cp -f "$T"/*.png "$D"/; chmod 644 "$D"/bg-*.png "$D"/ch-*.png "$D"/dl-*.png; chown root:root "$D"/bg-*.png "$D"/ch-*.png "$D"/dl-*.png
install -m 644 -o root -g root "$PY" "$M"
if [ -d "$O" ] && ls "$O"/ch-*.png >/dev/null 2>&1; then
  echo "== installo nell'overlay"; cp -f "$T"/*.png "$O"/; chmod 644 "$O"/bg-*.png "$O"/ch-*.png "$O"/dl-*.png; chown root:root "$O"/bg-*.png "$O"/ch-*.png "$O"/dl-*.png
else echo "(overlay: i PNG dei giochi non ci sono, salto: $O)"; fi
[ -f "$OM" ] && install -m 644 -o root -g root "$PY" "$OM" || echo "(overlay: modulo non presente, salto)"
echo "== controllo"
d=0; for f in "$T"/*.png; do cmp -s "$f" "$D/$(basename "$f")" || d=$((d+1)); done; echo "immagine, PNG diversi dal nuovo: $d"
cmp -s "$PY" "$M" && echo "immagine, modulo: identico al nuovo" || echo "ATTENZIONE: modulo diverso nell'immagine"
if [ -d "$O" ]; then d=0; for f in "$T"/*.png; do [ -f "$O/$(basename "$f")" ] && { cmp -s "$f" "$O/$(basename "$f")" || d=$((d+1)); }; done; echo "overlay, PNG diversi: $d"; fi
[ -f "$OM" ] && { cmp -s "$PY" "$OM" && echo "overlay, modulo: identico" || echo "ATTENZIONE: modulo diverso nell'overlay"; }
du -sh "$D" | sed 's/^/dimensione cartella giochi: /'
rm -rf "$T" "$T.vecchi" "$T.nuovi"
echo FATTO-TAVOLO
