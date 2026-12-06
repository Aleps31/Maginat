#!/bin/bash
# Maginat 0.1.4 - kernel 6.18.63 con chiave dei moduli FISSA (serve per i moduli esterni, es. wl).
# Fasi:  scarica (Mint, root) | costruisci (DENTRO la chroot) | firma (Mint, root)
V=6.18.63
OLD=6.18.62
KEYNAME=chiave-moduli-6.18.58.pem
NAME=vmlinuz-$V-magi-0.1
SB=/home/alessandropisanu/Scaricati/Maginat
SERIE_ATTESA=75D66FCA189D46BF3CD92D611627CD5DF195EC28

case "$1" in
scarica)
  if [ "$(id -u)" -ne 0 ]; then echo "ERRORE: serve root"; exit 1; fi
  mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
  cd /mnt/lfs/sources || exit 1
  wget -nc https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-$V.tar.xz || exit 1
  wget -q -O /tmp/sha256sums.asc https://cdn.kernel.org/pub/linux/kernel/v6.x/sha256sums.asc || exit 1
  grep " linux-$V.tar.xz\$" /tmp/sha256sums.asc | sha256sum -c - || { echo "ERRORE: SHA-256 non corrisponde"; exit 1; }
  cp -n linux-$V.tar.xz $SB/v0.1.4/sorgenti/ && chown alessandropisanu:alessandropisanu $SB/v0.1.4/sorgenti/linux-$V.tar.xz
  echo "SCARICA-FINITO"
  ;;
costruisci)
  if [ ! -d /sources ] || [ ! -x /usr/bin/make ] || [ ! -f /usr/lib/libc.so.6 ]; then
    echo "ERRORE: questa fase va lanciata DENTRO la chroot (prompt: (lfs chroot) root:/#)"
    exit 1
  fi
  cd /sources || exit 1
  for f in /sources/linux-$V.tar.xz /sources/$KEYNAME /boot/config-$OLD; do
    [ -f "$f" ] || { echo "ERRORE: manca $f"; exit 1; }
  done
  rm -rf "/sources/linux-$V"
  tar -xf linux-$V.tar.xz || exit 1
  cd linux-$V || exit 1
  cp /boot/config-$OLD .config || exit 1
  # chiave dei moduli con percorso assoluto: make non la rigenera piu'
  scripts/config --set-str MODULE_SIG_KEY /sources/$KEYNAME || exit 1
  make olddefconfig > /dev/null || exit 1
  grep -e '^CONFIG_MODULE_SIG_KEY=' .config
  grep -q "^CONFIG_MODULE_SIG_KEY=\"/sources/$KEYNAME\"" .config || { echo "ERRORE: percorso chiave non impostato"; exit 1; }
  for o in DM_CRYPT CRYPTO_XTS CRYPTO_AES_NI_INTEL MODULE_SIG_ALL LOCK_DOWN_KERNEL_FORCE_INTEGRITY USB_UAS BLK_DEV_INITRD DEVTMPFS EXT4_FS; do
    grep -q "^CONFIG_$o=y" .config || { echo "ERRORE: CONFIG_$o non e y nella configurazione"; exit 1; }
  done
  echo "inizio compilazione: $(date +%H:%M)"
  make -j"$(nproc)" > /sources/log-kernel-$V.txt 2>&1 || { echo "ERRORE nella compilazione, ultime righe:"; tail -n 25 /sources/log-kernel-$V.txt; exit 1; }
  echo "compilazione finita: $(date +%H:%M)"
  S=$(openssl x509 -inform DER -in certs/signing_key.x509 -noout -serial | cut -d= -f2)
  echo "serie del certificato nel kernel: $S"
  [ "$S" = "$SERIE_ATTESA" ] || { echo "ERRORE: la serie NON e quella attesa ($SERIE_ATTESA). Mi fermo prima di installare."; exit 1; }
  make INSTALL_MOD_STRIP=1 modules_install > /sources/log-kernel-moduli-$V.txt 2>&1 || { echo "ERRORE nei moduli:"; tail -n 25 /sources/log-kernel-moduli-$V.txt; exit 1; }
  [ -d /lib/modules/$V ] || { echo "ERRORE: mancano i moduli in /lib/modules/$V"; exit 1; }
  cp arch/x86/boot/bzImage /sources/$NAME.non-firmato || exit 1
  cp .config /boot/config-$V
  cp System.map /boot/System.map-$V
  M=$(find /lib/modules/$V -name '*.ko' | head -1)
  tail -c 28 "$M" | grep -q 'Module signature appended' && echo "moduli firmati: ok" || echo "ATTENZIONE: i moduli non risultano firmati"
  echo "serie che ha firmato un modulo: $(modinfo -F sig_key $(find /lib/modules/$V -name 'cfg80211.ko*' | head -1))"
  ls -l /sources/$NAME.non-firmato /boot/config-$V /boot/System.map-$V
  du -sh /lib/modules/$V
  echo "FATTO (l'albero /sources/linux-$V resta, serve per wl): ora esci dalla chroot con: exit"
  ;;
firma)
  if [ "$(id -u)" -ne 0 ]; then echo "ERRORE: serve root (usa: sudo -i)"; exit 1; fi
  if [ -d /sources ]; then echo "ERRORE: sei dentro la chroot: esci con exit"; exit 1; fi
  mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
  [ -f /mnt/lfs/sources/$NAME.non-firmato ] || { echo "ERRORE: manca il kernel non firmato (fase costruisci non fatta)"; exit 1; }
  MD=/mnt/lfs/usr/lib/modules
  [ -d $MD ] || MD=/mnt/lfs/lib/modules
  [ -d $MD/$V ] || { echo "ERRORE: mancano i moduli $V"; exit 1; }
  GPGF=$SB/v0.1.3/chiavi-maginat.tar.gz.gpg
  [ -f "$GPGF" ] || { echo "ERRORE: manca $GPGF"; exit 1; }
  trap 'rm -rf "$SB/chiavi-secureboot" "$SB/chiavi-aggiornamenti" "$SB/$KEYNAME"' EXIT
  GPG_TTY=$(tty)
  export GPG_TTY
  gpg --pinentry-mode loopback -d "$GPGF" | tar -xzf - -C "$SB" || { echo "ERRORE: chiavi non estratte"; exit 1; }
  K=$SB/chiavi-secureboot
  sbsign --key $K/maginat-sb.key --cert $K/maginat-sb.crt --output /mnt/lfs/boot/$NAME /mnt/lfs/sources/$NAME.non-firmato || exit 1
  sbverify --cert $K/maginat-sb.crt /mnt/lfs/boot/$NAME || exit 1
  rm -rf "$SB/chiavi-secureboot" "$SB/chiavi-aggiornamenti" "$SB/$KEYNAME"
  cp /mnt/lfs/sources/$NAME.non-firmato /root/$NAME.non-firmato
  B=/mnt/lfs/sources/backup-kernel-$OLD
  mkdir -p $B
  for f in vmlinuz-$OLD-magi-0.1 config-$OLD System.map-$OLD; do
    [ -e /mnt/lfs/boot/$f ] && mv /mnt/lfs/boot/$f $B/
  done
  [ -d $MD/$OLD ] && mv $MD/$OLD $B/modules-$OLD
  if grep -q "vmlinuz-$OLD-magi-0.1" /root/magi-iso.sh; then
    sed -i.prima-$V "s/vmlinuz-$OLD-magi-0.1/vmlinuz-$V-magi-0.1/" /root/magi-iso.sh
  fi
  grep -n "vmlinuz-$V" /root/magi-iso.sh
  ls -l /mnt/lfs/boot/vmlinuz-* /mnt/lfs/boot/config-* /mnt/lfs/boot/System.map-*
  ls $MD
  echo "-- riferimenti rimasti al vecchio kernel $OLD (da controllare):"
  grep -rIl -e "$OLD" /root/magi-overlay /root/magi-iso.sh /root/grub-principale.cfg 2>/dev/null | head
  echo "FATTO: kernel $V firmato e al suo posto; il vecchio e in $B (nell'immagine, escluso dalla ISO)"
  ;;
*)
  echo "uso: kernel-014.sh scarica (Mint, root) | costruisci (nella chroot) | firma (Mint, root)"
  exit 1
  ;;
esac
