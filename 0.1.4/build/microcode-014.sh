#!/bin/bash
# Maginat 0.1.4 - microcode Intel e AMD incorporato nel kernel (caricamento precoce senza initramfs).
# Fasi:  scarica (Mint, root) | costruisci (DENTRO la chroot)   poi: kernel-014.sh firma (Mint, root)
V=6.18.63
SERIE_ATTESA=75D66FCA189D46BF3CD92D611627CD5DF195EC28
SB=/home/alessandropisanu/Scaricati/Maginat
REPO=https://github.com/intel/Intel-Linux-Processor-Microcode-Data-Files

case "$1" in
scarica)
  if [ "$(id -u)" -ne 0 ]; then echo "ERRORE: serve root"; exit 1; fi
  mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
  ls /mnt/lfs/usr/lib/firmware/amd-ucode/*.bin >/dev/null 2>&1 || { echo "ERRORE: mancano i file AMD in /usr/lib/firmware/amd-ucode"; exit 1; }
  TAG=$(git ls-remote --tags --refs $REPO.git | sed 's|.*/||' | grep -E '^microcode-[0-9]{8}$' | sort | tail -n 1)
  [ -n "$TAG" ] || { echo "ERRORE: non trovo la versione del microcode Intel"; exit 1; }
  echo "ultima versione Intel: $TAG"
  cd /mnt/lfs/sources || exit 1
  wget -nc -O $TAG.tar.gz $REPO/archive/refs/tags/$TAG.tar.gz || exit 1
  sha256sum $TAG.tar.gz
  rm -rf ucode-fw ucode-tmp
  mkdir -p ucode-fw/amd-ucode ucode-tmp
  tar -xzf $TAG.tar.gz -C ucode-tmp || exit 1
  D=$(find ucode-tmp -mindepth 1 -maxdepth 1 -type d | head -n 1)
  [ -d "$D/intel-ucode" ] || { echo "ERRORE: manca intel-ucode nel pacchetto"; exit 1; }
  cp -a "$D/intel-ucode" ucode-fw/intel-ucode
  LIC=$(ls "$D" | grep -i -E '^licen[sc]e' | head -n 1)
  [ -n "$LIC" ] && cp "$D/$LIC" ucode-fw/LICENSE-intel-ucode || echo "ATTENZIONE: file di licenza non trovato nel pacchetto"
  cp /mnt/lfs/usr/lib/firmware/amd-ucode/*.bin ucode-fw/amd-ucode/
  echo "$TAG" > ucode-fw/VERSIONE-intel
  rm -rf ucode-tmp
  echo "file Intel: $(find ucode-fw/intel-ucode -maxdepth 1 -type f | wc -l)   file AMD: $(ls ucode-fw/amd-ucode | wc -l)   dimensione: $(du -sh ucode-fw | cut -f1)"
  cp -n $TAG.tar.gz $SB/v0.1.4/sorgenti/ && chown alessandropisanu:alessandropisanu $SB/v0.1.4/sorgenti/$TAG.tar.gz
  echo "SCARICA-FINITO"
  ;;
costruisci)
  if [ ! -d /sources ] || [ ! -x /usr/bin/make ] || [ ! -f /usr/lib/libc.so.6 ]; then
    echo "ERRORE: questa fase va lanciata DENTRO la chroot (prompt: (lfs chroot) root:/#)"
    exit 1
  fi
  exec > >(tee -a /sources/microcode-014.log) 2>&1
  T=/sources/linux-$V
  [ -f "$T/.config" ] || { echo "ERRORE: manca l'albero $T"; exit 1; }
  [ -d /sources/ucode-fw/intel-ucode ] && [ -d /sources/ucode-fw/amd-ucode ] || { echo "ERRORE: manca /sources/ucode-fw (fase scarica)"; exit 1; }
  cd "$T" || exit 1
  [ -f /sources/config-$V.prima-ucode ] || cp .config /sources/config-$V.prima-ucode
  grep -q '^CONFIG_FW_LOADER=y' .config || { echo "ERRORE: FW_LOADER non e y: il microcode incorporato non funzionerebbe"; exit 1; }
  LIST=$(cd /sources/ucode-fw && { find intel-ucode -maxdepth 1 -type f | sort; find amd-ucode -maxdepth 1 -type f -name '*.bin' | sort; } | tr '\n' ' ')
  LIST=${LIST% }
  echo "file da incorporare: $(echo $LIST | wc -w)"
  scripts/config --set-str EXTRA_FIRMWARE "$LIST" --set-str EXTRA_FIRMWARE_DIR /sources/ucode-fw
  make olddefconfig > /dev/null || exit 1
  grep -q '^CONFIG_EXTRA_FIRMWARE_DIR="/sources/ucode-fw"' .config || { echo "ERRORE: EXTRA_FIRMWARE_DIR non impostato"; exit 1; }
  N=$(grep '^CONFIG_EXTRA_FIRMWARE=' .config | tr ' ' '\n' | wc -l)
  echo "voci in EXTRA_FIRMWARE nella configurazione: $N"
  echo "inizio compilazione: $(date +%H:%M)"
  make -j"$(nproc)" > /sources/log-kernel-ucode-$V.txt 2>&1 || { echo "ERRORE nella compilazione, ultime righe:"; tail -n 25 /sources/log-kernel-ucode-$V.txt; exit 1; }
  echo "compilazione finita: $(date +%H:%M)"
  S=$(openssl x509 -inform DER -in certs/signing_key.x509 -noout -serial | cut -d= -f2)
  [ "$S" = "$SERIE_ATTESA" ] || { echo "ERRORE: serie del certificato diversa ($S)"; exit 1; }
  cp arch/x86/boot/bzImage /sources/vmlinuz-$V-magi-0.1.non-firmato || exit 1
  cp .config /boot/config-$V
  cp System.map /boot/System.map-$V
  echo "-- microcode incorporato nel kernel:"
  echo "   sezione .builtin_fw: $(readelf -S -W vmlinux | grep -E 'builtin_fw' | head -n 1)"
  echo "   nomi intel-ucode nel kernel: $(grep -a -o 'intel-ucode/[0-9a-f][0-9a-f]-[0-9a-f][0-9a-f]-[0-9a-f][0-9a-f]' vmlinux | sort -u | wc -l)"
  echo "   nomi amd-ucode nel kernel:   $(grep -a -o 'amd-ucode/microcode_amd[a-z0-9_]*\.bin' vmlinux | sort -u | wc -l)"
  ls -l /sources/vmlinuz-$V-magi-0.1.non-firmato
  echo "FATTO: ora esci dalla chroot con exit e lancia: kernel-014.sh firma"
  ;;
*)
  echo "uso: microcode-014.sh scarica (Mint, root) | costruisci (nella chroot)"
  exit 1
  ;;
esac
