#!/bin/bash
# Maginat 0.1.4 - icone di rete (Wi-Fi/cavo di nm-applet) piatte, in stile con le altre icone della barra.
# Da ROOT, fuori dalla chroot. Rilanciabile. Backup in /root/backup-rete-014. Ripristino: bash installa-rete-014b.sh ripristina
set -u
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
LFS=/mnt/lfs; OV=/root/magi-overlay; BK=/root/backup-rete-014
D=/home/alessandropisanu/Scaricati/Maginat/v0.1.4
mountpoint -q "$LFS" || mount -o loop /root/lfs.img "$LFS"
[ -d "$OV" ] || { echo "ERRORE: manca $OV"; exit 1; }
HI=usr/share/icons/hicolor
cache() {
  chroot "$LFS" /usr/bin/env -i PATH=/usr/bin:/bin gtk-update-icon-cache -f -t /usr/share/icons/hicolor
  cp -f "$LFS/$HI/icon-theme.cache" "$OV/$HI/icon-theme.cache"
}
if [ "${1:-}" = ripristina ]; then
  [ -f "$BK/rete-prima.tar" ] || { echo "Niente da ripristinare (manca $BK/rete-prima.tar)"; exit 1; }
  tar -xf "$BK/rete-prima.tar" -C "$LFS"
  [ -f "$BK/rete-nuove.txt" ] && while read -r f; do rm -f "$LFS/$f" "$OV/$f"; done < "$BK/rete-nuove.txt"
  [ -f "$BK/overlay-prima.tar" ] && tar -xf "$BK/overlay-prima.tar" -C "$OV"
  cache
  echo RIPRISTINATO; exit 0
fi
[ -f "$D/rete-icone-014b.tar" ] || { echo "ERRORE: manca $D/rete-icone-014b.tar"; exit 1; }
[ -f "$LFS/$HI/index.theme" ] || { echo "ERRORE: immagine non montata o senza hicolor"; exit 1; }
mkdir -p "$BK"
T=$LFS/tmp/rete-gen
rm -rf "$T"; mkdir -p "$T"; tar -xf "$D/rete-icone-014b.tar" -C "$T"
# backup: elenco dei file nm-* che esistono (si rimettono con ripristina), e di quelli che non esistono ancora
if [ ! -f "$BK/rete-prima.tar" ]; then
  ( cd "$LFS" && find $HI -path '*/apps/nm-*.png' -print0 | tar --null -T - -cf "$BK/rete-prima.tar" )
  ( cd "$OV" && find $HI -path '*/apps/nm-*.png' -print0 2>/dev/null | tar --null -T - -cf "$BK/overlay-prima.tar" 2>/dev/null ) || true
  : > "$BK/rete-nuove.txt"
fi
chroot "$LFS" /usr/bin/env -i PATH=/usr/bin:/bin bash -c 'cd /tmp/rete-gen && gcc -w -O2 genera-icone-rete.c -o gen $(pkg-config --cflags --libs gtk+-3.0) -lm' || { echo "ERRORE: compilazione del generatore fallita"; rm -rf "$T"; exit 1; }
PRIMA=$(mktemp); ( cd "$LFS" && find $HI -path '*/apps/nm-*.png' | sort ) > "$PRIMA"
chroot "$LFS" /usr/bin/env -i PATH=/usr/bin:/bin bash /tmp/rete-gen/rete-gen.sh || { echo "ERRORE nella creazione delle icone"; rm -rf "$T"; exit 1; }
DOPO=$(mktemp); ( cd "$LFS" && find $HI -path '*/apps/nm-*.png' | sort ) > "$DOPO"
comm -13 "$PRIMA" "$DOPO" >> "$BK/rete-nuove.txt"; sort -u -o "$BK/rete-nuove.txt" "$BK/rete-nuove.txt"
# stesso contenuto nell'overlay
while read -r f; do
  mkdir -p "$OV/$(dirname "$f")"; cp -f "$LFS/$f" "$OV/$f"
done < "$DOPO"
rm -rf "$T" "$PRIMA" "$DOPO"
cache
echo "icone nm-* nell'immagine: $(find $LFS/$HI -path '*/apps/nm-*.png' | wc -l)  (nuove create: $(wc -l < $BK/rete-nuove.txt))"
echo FATTO-RETE
