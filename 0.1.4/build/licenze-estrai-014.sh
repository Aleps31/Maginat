#!/bin/bash
# Maginat 0.1.4 - estrae i testi di licenza dei pacchetti nuovi dai sorgenti e li mette in
# usr/share/licenses/<pacchetto> (immagine + overlay). Da Mint, come root (NON dentro la chroot). Rilanciabile.
LFS=/mnt/lfs
OV=/root/magi-overlay
S=$LFS/sources
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: serve root"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot: esci con exit"; exit 1; }
mountpoint -q $LFS || { echo "ERRORE: $LFS non e montato"; exit 1; }
[ -d $OV/usr/share/licenses ] || { echo "ERRORE: manca l'overlay"; exit 1; }

estrai() {   # estrai <tarball> <cartella-di-licenza> [schema extra]
  local t="$S/$1" d="$2" tmp
  [ -f "$t" ] || { echo "MANCA IL SORGENTE: $1"; return; }
  tmp=$(mktemp -d)
  tar -tf "$t" 2>/dev/null | grep -i -E '^[^/]+/(COPYING[^/]*|LICEN[SC]E[^/]*|COPYRIGHT[^/]*|NOTICE[^/]*|docs/license\.rst|DOC/[^/]*licen[sc]e[^/]*|LICENSES/[^/]+)$' > "$tmp/lista"
  if [ ! -s "$tmp/lista" ]; then echo "NESSUN FILE DI LICENZA in $1"; rm -rf "$tmp"; return; fi
  mkdir -p "$tmp/x"
  tar -xf "$t" -C "$tmp/x" -T "$tmp/lista" 2>/dev/null
  mkdir -p "$LFS/usr/share/licenses/$d" "$OV/usr/share/licenses/$d"
  find "$tmp/x" -type f -exec cp -f {} "$LFS/usr/share/licenses/$d/" \;
  cp -f "$LFS/usr/share/licenses/$d/"* "$OV/usr/share/licenses/$d/"
  echo "$d: $(ls "$LFS/usr/share/licenses/$d" | tr '\n' ' ')"
  rm -rf "$tmp"
}

echo "== testi di licenza dai sorgenti"
estrai 7zip-26.06.tar.gz                    7zip-26.06
estrai thunar-archive-plugin-0.6.0.tar.xz   thunar-archive-plugin-0.6.0
estrai libgusb-0.4.9.tar.gz                 libgusb-0.4.9
estrai libfprint-v1.94.10.tar.gz            libfprint-1.94.10
estrai fprintd-v1.94.5.tar.gz               fprintd-1.94.5
estrai libva-2.22.0.tar.bz2                 libva-2.22.0
estrai libva-utils-2.22.0.tar.bz2           libva-utils-2.22.0
estrai libvdpau-1.5.tar.bz2                 libvdpau-1.5
estrai Vulkan-Headers-1.4.321.tar.gz        Vulkan-Headers-1.4.321
estrai Vulkan-Loader-1.4.321.tar.gz         Vulkan-Loader-1.4.321
estrai Vulkan-Tools-1.4.321.tar.gz          Vulkan-Tools-1.4.321
estrai glslang-15.4.0.tar.gz                glslang-15.4.0
estrai gmmlib-22.8.1.tar.gz                 gmmlib-22.8.1
estrai intel-media-25.2.6.tar.gz            intel-media-driver-25.2.6
estrai mesa-25.1.8.tar.xz                   mesa-25.1.8
estrai mesa-demos-9.0.0.tar.xz              mesa-demos-9.0.0
estrai microcode-20261110.tar.gz            intel-ucode

echo "== microcode AMD"
if [ -f $LFS/usr/lib/firmware/LICENSE.amd-ucode ]; then
  for b in $LFS $OV; do mkdir -p $b/usr/share/licenses/amd-ucode; cp -f $LFS/usr/lib/firmware/LICENSE.amd-ucode $b/usr/share/licenses/amd-ucode/; done
  echo "amd-ucode: LICENSE.amd-ucode"
else
  echo "MANCA /usr/lib/firmware/LICENSE.amd-ucode (cerco altrove):"; find $LFS/usr/lib/firmware -maxdepth 2 -iname '*amd*ucode*licen*' | head
fi

echo "== kernel 6.18.63 (copia della cartella di licenza del kernel precedente)"
for b in $LFS $OV; do
  if [ -d $b/usr/share/licenses/linux-6.18.58 ] && [ ! -d $b/usr/share/licenses/linux-6.18.63 ]; then cp -a $b/usr/share/licenses/linux-6.18.58 $b/usr/share/licenses/linux-6.18.63; fi
done
echo "linux-6.18.63: $(ls $LFS/usr/share/licenses/linux-6.18.63 2>&1 | tr '\n' ' ')"

echo "== broadcom-wl e intel-ucode (gia presenti):"
ls $LFS/usr/share/licenses/broadcom-wl $LFS/usr/share/licenses/intel-ucode
echo "== altri sorgenti da controllare (GLU, ecc.):"
ls $S | grep -i -E 'glu|libsndfile|nanosvg' | head
echo "LICENZE-ESTRATTE-FINITO"
