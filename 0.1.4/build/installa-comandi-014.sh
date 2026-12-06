#!/bin/bash
# Installa il comando "maginat-update" (aggiornamenti da terminale) nell'immagine e nell'overlay
set -e
D=/home/alessandropisanu/Scaricati/Maginat/v0.1.4
B=/root/backup-comandi-014
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
if [ "$1" = ripristina ]; then
  for R in /mnt/lfs /root/magi-overlay; do rm -f $R/usr/bin/maginat-update $R/usr/bin/magi-pkg $R/usr/bin/maginat-aggiorna-sistema; done
  echo RIPRISTINATO; exit 0
fi
[ -f "$D/maginat-update-014" ] || { echo "ERRORE: manca $D/maginat-update-014"; exit 1; }
[ -x /mnt/lfs/usr/sbin/maginat-aggiorna-sistema ] || { echo "ERRORE: immagine non montata o file mancante"; exit 1; }
mkdir -p $B
for R in /mnt/lfs /root/magi-overlay; do
  mkdir -p $R/usr/bin
  [ -e $R/usr/bin/maginat-update ] && cp -a $R/usr/bin/maginat-update $B/ || true
  install -m 755 "$D/maginat-update-014" $R/usr/bin/maginat-update
  for c in magi-pkg maginat-aggiorna-sistema; do
    [ -e $R/usr/bin/$c ] || ln -s ../sbin/$c $R/usr/bin/$c
  done
done
chroot /mnt/lfs /usr/bin/env -i PATH=/usr/bin:/bin bash -c 'command -v maginat-update magi-pkg maginat-aggiorna-sistema; maginat-update help | head -3'
echo COMANDI-OK
