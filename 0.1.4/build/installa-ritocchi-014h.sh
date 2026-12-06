#!/bin/bash
# Maginat 0.1.4 - ritocchi (h):
#  1) widget: via "Collegamenti rapidi" (restano 6 widget)
#  2) notifica del Gestore dell'energia (batteria staccata / alimentatore): niente piu' icona "foto" (icona mancante) ma spina/batteria in PNG
# Da ROOT, fuori dalla chroot. Rilanciabile. Backup in /root/backup-ritocchi-014h. Ripristino: bash installa-ritocchi-014h.sh ripristina
set -u
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
LFS=/mnt/lfs; OV=/root/magi-overlay; BK=/root/backup-ritocchi-014h
D=/home/alessandropisanu/Scaricati/Maginat/v0.1.4
T=/root/ritocchi-tmp
SRC=usr/share/maginat/src; PLG=usr/lib/xfce4/panel/plugins
NOMI="volume luminosita bluetooth batteria widget stampante rete"
mountpoint -q "$LFS" || mount -o loop /root/lfs.img "$LFS"
[ -d "$OV" ] || { echo "ERRORE: manca $OV"; exit 1; }
CH() { chroot "$LFS" /usr/bin/env -i PATH=/usr/bin:/usr/sbin:/bin:/sbin HOME=/root TERM=xterm "$@"; }
compila() {
  local M="" d RC=0
  for d in dev proc sys; do mountpoint -q "$LFS/$d" || { mount --bind /$d "$LFS/$d" && M="$M $d"; }; done
  CH bash -c 'bash /usr/share/maginat/src/build-maginat-barra.sh && bash /usr/share/maginat/src/build-maginat-tray.sh' || RC=1
  for d in $M; do umount "$LFS/$d"; done
  return $RC
}
copia_binari() {
  cp -a "$LFS/$PLG/libmaginat-barra.so" "$OV/$PLG/libmaginat-barra.so"
  for n in $NOMI; do cp -a "$LFS/$PLG/libmaginat-$n.so" "$OV/$PLG/libmaginat-$n.so"; done
  cp -a "$LFS/usr/bin/maginat-tray" "$OV/usr/bin/maginat-tray"
  echo "== plugin: immagine $(stat -c %s $LFS/$PLG/libmaginat-barra.so) byte, overlay $(stat -c %s $OV/$PLG/libmaginat-barra.so) byte (devono essere uguali)"
}
cache() {
  CH gtk-update-icon-cache -f -t /usr/share/icons/hicolor 2>&1 | tail -1
  cp -a "$LFS/usr/share/icons/hicolor/icon-theme.cache" "$OV/usr/share/icons/hicolor/icon-theme.cache" 2>/dev/null || true
}
if [ "${1:-}" = ripristina ]; then
  [ -d "$BK" ] || { echo "Niente da ripristinare (manca $BK)"; exit 1; }
  for R in "$LFS" "$OV"; do
    n=$(basename "$R")
    [ -e "$BK/$n-maginat-widget.c" ] && cp -a "$BK/$n-maginat-widget.c" "$R/$SRC/maginat-widget.c"
    [ -f "$BK/NUOVE-ICONE.txt" ] && while read -r f; do rm -f "$R/$f"; done < "$BK/NUOVE-ICONE.txt"
    [ -f "$BK/SVG-SPENTI.txt" ] && while read -r f; do [ -e "$R/$f.maginat-off" ] && mv "$R/$f.maginat-off" "$R/$f"; done < "$BK/SVG-SPENTI.txt"
  done
  compila && copia_binari
  cache
  [ -f "$BK/TEMI-SVG.txt" ] && while read -r t; do CH gtk-update-icon-cache -f -t "/usr/share/icons/$t" >/dev/null 2>&1; [ -d "$OV/usr/share/icons/$t" ] && cp -a "$LFS/usr/share/icons/$t/icon-theme.cache" "$OV/usr/share/icons/$t/" 2>/dev/null; done < "$BK/TEMI-SVG.txt"
  echo RIPRISTINATO "(riavvia la sessione)"; exit 0
fi
[ -f "$D/ritocchi-014h.tar" ] || { echo "ERRORE: manca $D/ritocchi-014h.tar"; exit 1; }
[ -f "$LFS/$SRC/maginat-widget.c" ] && [ -f "$LFS/$SRC/build-maginat-barra.sh" ] || { echo "ERRORE: immagine non montata o senza la barra 014g"; exit 1; }
rm -rf "$T"; mkdir -p "$T" "$BK"; tar -xf "$D/ritocchi-014h.tar" -C "$T"
for R in "$LFS" "$OV"; do n=$(basename "$R"); [ -e "$BK/$n-maginat-widget.c" ] || cp -a "$R/$SRC/maginat-widget.c" "$BK/$n-maginat-widget.c"; done

echo "== 1) widget senza Collegamenti rapidi"
for R in "$LFS" "$OV"; do install -m 644 "$T/maginat-widget.c" "$R/$SRC/maginat-widget.c"; done
grep -c 'IW_LINK' "$LFS/$SRC/maginat-widget.c" | sed 's/^/   riferimenti rimasti a IW_LINK (deve essere 0): /'
compila || { echo "ERRORE: compilazione fallita. Ripristino con: bash $0 ripristina"; exit 1; }
copia_binari

echo "== 2) icone della notifica batteria/alimentatore"
BIN=$(ls "$LFS"/usr/bin/xfce4-power-manager "$LFS"/usr/sbin/xfce4-power-manager 2>/dev/null | head -1)
[ -n "$BIN" ] || { echo "   ATTENZIONE: xfce4-power-manager non trovato nell'immagine, salto le icone"; echo FATTO-RITOCCHI; exit 0; }
NOMI_ICONE=$(grep -a -o -E '(xfpm-)?(ac-adapter|battery)[a-z0-9-]*' "$BIN" | grep -E '^(xfpm-ac-adapter|xfpm-battery-[a-z-]+|ac-adapter[a-z-]*|battery-[a-z-]+)$' | sort -u)
# nomi sempre coperti (anche se non trovati nel binario)
NOMI_ICONE=$(printf '%s\n%s\n' "$NOMI_ICONE" "xfpm-ac-adapter
ac-adapter
ac-adapter-symbolic
xfpm-battery-discharging
xfpm-battery-040" | sort -u | sed '/^$/d')
echo "   nomi esaminati:" $NOMI_ICONE
: > "$BK/NUOVE-ICONE.txt.tmp"; : > "$BK/SVG-SPENTI.txt.tmp"; : > "$BK/TEMI-SVG.txt.tmp"
fatte=0; esistenti=0
for n in $NOMI_ICONE; do
  # c'e' gia' un PNG in qualche tema? allora non tocco nulla
  if [ -n "$(find "$LFS/usr/share/icons" "$LFS/usr/share/pixmaps" -name "$n.png" 2>/dev/null | head -1)" ]; then esistenti=$((esistenti+1)); continue; fi
  # gli SVG con questo nome non si possono caricare (manca il loader SVG): li metto da parte, altrimenti vincerebbero sul PNG
  for R in "$LFS" "$OV"; do
    find "$R/usr/share/icons" -name "$n.svg" 2>/dev/null | while read -r f; do
      rel=${f#$R/}; echo "   SVG messo da parte ($(basename "$R")): $rel"
      mv "$f" "$f.maginat-off"
      echo "$rel" >> "$BK/SVG-SPENTI.txt.tmp"; echo "$rel" | cut -d/ -f4 >> "$BK/TEMI-SVG.txt.tmp"
    done
  done
  case "$n" in *ac*|*adapter*) tipo=spina ;; *) tipo=batteria ;; esac
  for s in 16 22 24 32 48 64; do
    rel="usr/share/icons/hicolor/${s}x${s}/status/$n.png"
    for R in "$LFS" "$OV"; do
      mkdir -p "$R/$(dirname "$rel")"
      install -m 644 "$T/png/$tipo-$s.png" "$R/$rel"
    done
    echo "$rel" >> "$BK/NUOVE-ICONE.txt.tmp"
  done
  fatte=$((fatte+1))
done
sort -u "$BK/NUOVE-ICONE.txt.tmp" > "$BK/NUOVE-ICONE.txt"; rm -f "$BK/NUOVE-ICONE.txt.tmp"
sort -u "$BK/SVG-SPENTI.txt.tmp" > "$BK/SVG-SPENTI.txt"; sort -u "$BK/TEMI-SVG.txt.tmp" > "$BK/TEMI-SVG.txt"; rm -f "$BK/SVG-SPENTI.txt.tmp" "$BK/TEMI-SVG.txt.tmp"
while read -r t; do [ -n "$t" ] || continue; CH gtk-update-icon-cache -f -t "/usr/share/icons/$t" >/dev/null 2>&1; [ -d "$OV/usr/share/icons/$t" ] && cp -a "$LFS/usr/share/icons/$t/icon-theme.cache" "$OV/usr/share/icons/$t/" 2>/dev/null; done < "$BK/TEMI-SVG.txt"
echo "   icone create: $fatte nomi (gia' presenti come PNG: $esistenti)"
cache
rm -rf "$T"
echo FATTO-RITOCCHI
