#!/bin/bash
# Maginat 0.1.4 - dimagrimento ISO: toglie le informazioni di debug dai file grossi (stesso funzionamento)
# e aggiunge alla ISO le esclusioni delle librerie statiche. Da Mint, come root (NON dentro la chroot). Rilanciabile.
LFS=/mnt/lfs
PKG=$LFS/sources/pacchetto-014/root
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: serve root"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot: esci con exit"; exit 1; }
mountpoint -q $LFS || { echo "ERRORE: $LFS non e montato"; exit 1; }
[ -d $LFS/usr/lib ] || { echo "ERRORE: immagine non valida"; exit 1; }
command -v strip >/dev/null || { echo "ERRORE: manca strip"; exit 1; }

echo "== 1/3 pulizia (strip --strip-unneeded) dei file grossi, immagine e pacchetto-014"
LISTA="usr/lib/dri/iHD_drv_video.so usr/bin/gs usr/lib/libLLVM.so.20.1 usr/lib/libgallium-25.1.8.so usr/lib/libvulkan_intel.so usr/lib/libvulkan_radeon.so usr/lib/sane/libsane-genesys.so.1.4.0"
TOT=0
for base in "$LFS" "$PKG"; do
  for f in $LISTA; do
    p="$base/$f"
    [ -f "$p" ] && [ ! -L "$p" ] || continue
    if ! file "$p" | grep -q 'not stripped'; then echo "gia pulito: ${p#$LFS/}"; continue; fi
    prima=$(stat -c %s "$p")
    cp -p "$p" /tmp/strip-tmp || exit 1
    if ! strip --strip-unneeded /tmp/strip-tmp; then echo "ERRORE strip: ${p#$LFS/}"; rm -f /tmp/strip-tmp; continue; fi
    if ! file /tmp/strip-tmp | grep -q 'ELF'; then echo "ERRORE: risultato non valido: ${p#$LFS/}"; rm -f /tmp/strip-tmp; continue; fi
    dopo=$(stat -c %s /tmp/strip-tmp)
    cat /tmp/strip-tmp > "$p" && rm -f /tmp/strip-tmp || exit 1
    TOT=$((TOT + prima - dopo))
    printf '%5d MB -> %4d MB  %s\n' $((prima/1048576)) $((dopo/1048576)) "${p#$LFS/}"
  done
done
echo "risparmiati in totale (immagine + pacchetto): $((TOT/1048576)) MB"
if [ -d "$PKG" ]; then
  tar -C "$PKG" -cf $LFS/sources/pacchetto-014-tutto.tar . && echo "pacchetto-014-tutto.tar rigenerato: $(du -h $LFS/sources/pacchetto-014-tutto.tar | cut -f1)"
fi

echo "== 2/3 esclusioni nelle ISO (librerie statiche, sanitizer, Python config)"
EXTRA='"usr/lib/*.a" "usr/lib/python3.13/config-*" "usr/lib/libasan*" "usr/lib/libtsan*" "usr/lib/liblsan*" "usr/lib/libubsan*" "usr/lib/libhwasan*"'
for s in /root/magi-iso.sh /root/magi-iso-prova.sh; do
  [ -f "$s" ] || { echo "manca $s"; continue; }
  if grep -q -F '"usr/lib/*.a"' "$s"; then echo "gia fatto: $s"; continue; fi
  grep -c -F '"usr/lib/modules/6.16.1"' "$s" | grep -q '^1$' || { echo "ATTENZIONE: punto di inserimento non trovato in $s, non modificato"; continue; }
  cp -n "$s" "$s.prima-dimagrimento"
  sed -i "s|\"usr/lib/modules/6.16.1\"|$EXTRA \"usr/lib/modules/6.16.1\"|" "$s"
  grep -c -F '"usr/lib/*.a"' "$s" | sed "s|^|$s: righe modificate: |"
done

echo "== 3/3 controllo"
for f in usr/lib/dri/iHD_drv_video.so usr/bin/gs usr/lib/libLLVM.so.20.1; do
  printf '%-36s %s\n' "$f" "$(file -b $LFS/$f | cut -c1-70)"
done
echo "DIMAGRIMENTO-FINITO: ora la ISO si ricostruisce piu leggera."
