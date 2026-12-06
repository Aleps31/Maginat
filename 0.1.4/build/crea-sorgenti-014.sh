#!/bin/bash
# Maginat 0.1.4 - crea maginat-0.1.4-sources.tar con i sorgenti dei pacchetti nuovi/cambiati.
# Come UTENTE NORMALE (non root), serve /mnt/lfs montato. Rilanciabile: non cancella nulla
# (un tar precedente viene rinominato .prima-<ora>).
set -e
V=/home/alessandropisanu/Scaricati/Maginat/v0.1.4
D=$V/sorgenti-014
T=$V/maginat-0.1.4-sources.tar
S=/mnt/lfs/sources
L=/mnt/lfs/usr/share/licenses
[ "$(id -u)" -ne 0 ] || { echo "ERRORE: lancialo come utente normale"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
mkdir -p "$D"

echo "== 1/5 copio i tarball dei sorgenti"
LISTA="linux-6.18.63.tar.xz microcode-20261110.tar.gz
7zip-26.06.tar.gz xarchiver-0.5.4.27.tar.gz thunar-archive-plugin-0.6.0.tar.xz
libgusb-0.4.9.tar.gz libfprint-v1.94.10.tar.gz fprintd-v1.94.5.tar.gz
mesa-25.1.8.tar.xz libva-2.22.0.tar.bz2 libva-utils-2.22.0.tar.bz2 libvdpau-1.5.tar.bz2
Vulkan-Headers-1.4.321.tar.gz Vulkan-Loader-1.4.321.tar.gz Vulkan-Tools-1.4.321.tar.gz
glslang-15.4.0.tar.gz gmmlib-22.8.1.tar.gz intel-media-25.2.6.tar.gz
mesa-demos-9.0.0.tar.xz glu-9.0.3.tar.xz intel-vaapi-driver-2.4.1.tar.bz2
epson-inkjet-printer-escpr_1.7.17.orig.tar.gz
foo2zjs-20200505dfsg0-patched.tar.xz foomatic-db_20230202.orig.tar.xz foomatic-db_20230202-1.debian.tar.xz"
manca=0
for f in $LISTA; do
  if [ -f "$S/$f" ]; then cp -f "$S/$f" "$D/"; else echo "MANCA: $f"; manca=1; fi
done
[ $manca -eq 0 ] || { echo "ERRORE: mancano dei sorgenti, non creo il tar"; exit 1; }

echo "== 2/5 configurazione del kernel 6.18.63"
[ -f $S/linux-6.18.63/.config ] || { echo "ERRORE: manca $S/linux-6.18.63/.config"; exit 1; }
cp -f $S/linux-6.18.63/.config "$D/config-linux-6.18.63"
grep -E '^CONFIG_(HID_ASUS|MODULE_SIG|SECURITY_LOCKDOWN_LSM|EXTRA_FIRMWARE)=' "$D/config-linux-6.18.63" | cut -c1-110

echo "== 3/5 Broadcom wl (albero senza file compilati) e microcode AMD"
[ -d $S/broadcom-sta-6.17 ] || { echo "ERRORE: manca $S/broadcom-sta-6.17"; exit 1; }
tar -C $S --exclude='*.ko' --exclude='*.o' --exclude='*.mod' --exclude='*.mod.c' --exclude=modules.order \
    --exclude=Module.symvers --exclude='.*.cmd' --exclude=.git -czf "$D/broadcom-sta-6.17-sorgenti.tar.gz" broadcom-sta-6.17
[ -d $S/broadcom-sta-6.17/.git ] && git -C $S/broadcom-sta-6.17 rev-parse --short HEAD 2>/dev/null | sed 's/^/broadcom-sta commit: /' || true
A=/mnt/lfs/lib/firmware/amd-ucode
[ -d $A ] || A=/mnt/lfs/usr/lib/firmware/amd-ucode
ls $A/*.bin >/dev/null || { echo "ERRORE: mancano i microcode AMD in $A"; exit 1; }
TMP=$(mktemp -d)
mkdir "$TMP/amd-ucode-firmware"
cp -f $A/*.bin "$TMP/amd-ucode-firmware/"
cp -f $L/amd-ucode/copyright-amd64-microcode.txt "$TMP/amd-ucode-firmware/" 2>/dev/null || echo "ATTENZIONE: manca il testo di licenza AMD in $L/amd-ucode"
tar -C "$TMP" -czf "$D/amd-ucode-firmware.tar.gz" amd-ucode-firmware
# confronto con linux-firmware (origine dei microcode AMD): devono essere identici
FW=$V/sorgenti/linux-firmware-20261019.tar.gz
if [ -f "$FW" ]; then
  mkdir "$TMP/fw"
  tar -xzf "$FW" -C "$TMP/fw" --wildcards '*/amd-ucode/*' 2>/dev/null || true
  for f in $A/*.bin; do
    b=${f##*/}; o=$(ls "$TMP"/fw/*/amd-ucode/$b 2>/dev/null | head -1)
    if [ -n "$o" ]; then cmp -s "$f" "$o" && r=identico || r=DIVERSO; else r="non trovato nel tarball"; fi
    echo "AMD $b: $r rispetto a linux-firmware-20261019"
  done
else echo "ATTENZIONE: manca $FW, confronto AMD saltato"; fi
rm -rf "$TMP"

echo "== 4/5 LEGGIMI e somme di controllo"
cat > "$D/LEGGIMI.txt" <<'EOF'
Maginat 0.1.4 - sources of the third-party packages added or changed in this release.
Maginat 0.1.4 - sorgenti dei pacchetti di terzi aggiunti o cambiati in questa release.
Maginat 0.1.4 - fuentes de los paquetes de terceros añadidos o cambiados en esta release.

Linux 6.18.63 + config-linux-6.18.63 (kernel configuration, with the CPU microcode built in).
microcode-20261110.tar.gz: Intel CPU microcode (unmodified).
amd-ucode-firmware.tar.gz: AMD CPU microcode (unmodified, from linux-firmware 20261019) with the AMD license text.
broadcom-sta-6.17-sorgenti.tar.gz: Broadcom wl Wi-Fi driver tree (broadcom-sta 6.30.223.271, patched port for newer kernels), without compiled files.
libgusb, libfprint, fprintd: fingerprint readers.
7zip, xarchiver, thunar-archive-plugin: archives.
epson-inkjet-printer-escpr_1.7.17.orig.tar.gz: Epson ESC/P-R printer drivers (GPL-2.0-or-later).
foo2zjs-20200505dfsg0-patched.tar.xz: foo2zjs printer drivers (HP LaserJet 1018/1020/P1102..., Dell, Konica Minolta, Kyocera...), Debian-patched tree (GPL-2.0-or-later); the printer firmware files are NOT included.
foomatic-db_20230202 (orig + debian): Foomatic printer database, source of the ~4300 compressed PPD files (foomatic-db-compressed-ppds) in the system.
mesa, libva, libva-utils, libvdpau, Vulkan-Headers/Loader/Tools, glslang, gmmlib, intel-media, intel-vaapi-driver (i965), glu, mesa-demos: graphics and video.

Licenses / Licenze / Licencias: /usr/share/licenses (in the system / nel sistema / en el sistema).
Other sources / Altri sorgenti / Otras fuentes: releases v0.1.3, v0.1.2, v0.1.1, v0.1.
EOF
rm -f "$D/SHA256SUMS-sorgenti.txt"
( cd "$D" && sha256sum $(ls | grep -v -E '^SHA256SUMS') > SHA256SUMS-sorgenti.txt )
wc -l < "$D/SHA256SUMS-sorgenti.txt" | sed 's/^/file con somma di controllo: /'

echo "== controllo: sorgenti recenti in $S NON inclusi (da valutare)"
find $S -maxdepth 1 -type f -newermt 2026-11-10 -printf '%f\n' | grep -v -E '^(config-|.*\.prima|.*\.log$)' | sort | while read -r f; do [ -e "$D/$f" ] || echo "  $f"; done

echo "== 5/5 creo il tar"
if [ -f "$T" ]; then mv "$T" "$T.prima-$(date +%H%M)"; echo "vecchio tar rinominato"; fi
tar -cf "$T" -C "$D" .
tar -tf "$T" | grep -c . | sed 's/^/file nel tar: /'
ls -l "$T"
sha256sum "$T"
echo "FATTO-SORGENTI-014"
