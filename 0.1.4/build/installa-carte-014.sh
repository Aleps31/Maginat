#!/bin/bash
# Maginat 0.1.4 - installa le nuove facce delle carte (520 PNG) nei giochi. Da ROOT, FUORI dalla chroot. Rilanciabile.
# Sostituisce solo i file c-*.png in /usr/share/maginat/giochi (immagine e overlay). Backup: /root/backup-carte-014.tar
set -e
TAR=/home/alessandropisanu/Scaricati/Maginat/v0.1.4/carte-014.tar
D=/mnt/lfs/usr/share/maginat/giochi
O=/root/magi-overlay/usr/share/maginat/giochi
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
[ -f "$TAR" ] || { echo "ERRORE: manca $TAR"; exit 1; }
[ -d "$D" ] || { echo "ERRORE: manca $D"; exit 1; }
T=$(mktemp -d); tar -xf "$TAR" -C "$T"
N=$(ls "$T" | wc -l); echo "carte nuove: $N"
[ "$N" -eq 520 ] || { echo "ERRORE: attesi 520 file"; exit 1; }
echo "== controllo che i nomi coincidano con quelli attuali"
ls "$D" | grep '^c-' | sort > "$T.vecchi"; ls "$T" | sort > "$T.nuovi"
if ! cmp -s "$T.vecchi" "$T.nuovi"; then echo "ERRORE: i nomi sono diversi, non tocco nulla:"; diff "$T.vecchi" "$T.nuovi" | head; exit 1; fi
echo "nomi uguali (520)"
[ -f /root/backup-carte-014.tar ] || ( cd "$D" && tar -cf /root/backup-carte-014.tar c-*.png )
echo "backup: $(ls -l /root/backup-carte-014.tar | awk '{print $5}') byte in /root/backup-carte-014.tar"
echo "== installo nell'immagine"
cp -f "$T"/c-*.png "$D"/; chmod 644 "$D"/c-*.png; chown root:root "$D"/c-*.png
if [ -d "$O" ] && ls "$O"/c-*.png >/dev/null 2>&1; then
  echo "== installo nell'overlay"; cp -f "$T"/c-*.png "$O"/; chmod 644 "$O"/c-*.png; chown root:root "$O"/c-*.png
else echo "(overlay: i PNG dei giochi non ci sono, salto: $O)"; fi
echo "== controllo"
d=0; for f in "$T"/c-*.png; do cmp -s "$f" "$D/$(basename "$f")" || d=$((d+1)); done; echo "immagine, file diversi dall'originale nuovo: $d"
[ -d "$O" ] && { d=0; for f in "$T"/c-*.png; do [ -f "$O/$(basename "$f")" ] && { cmp -s "$f" "$O/$(basename "$f")" || d=$((d+1)); }; done; echo "overlay, file diversi: $d"; }
du -sh "$D" | sed 's/^/dimensione cartella giochi: /'
rm -rf "$T" "$T.vecchi" "$T.nuovi"
echo FATTO-CARTE
