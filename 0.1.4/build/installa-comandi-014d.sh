#!/bin/bash
# Installa il comando "magi" (aggiornamenti e pacchetti da terminale) nell'immagine e nell'overlay
set -e
D=/home/alessandropisanu/Scaricati/Maginat/v0.1.4
B=/root/backup-comandi-014
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
if [ "$1" = ripristina ]; then
  for R in /mnt/lfs /root/magi-overlay; do rm -f $R/usr/bin/magi $R/usr/bin/magi-up $R/usr/bin/maginat-update; done
  echo RIPRISTINATO; exit 0
fi
[ -f "$D/magi-014b" ] || { echo "ERRORE: manca $D/magi-014b"; exit 1; }
[ -x /mnt/lfs/usr/sbin/maginat-aggiorna-sistema ] || { echo "ERRORE: immagine non montata o file mancante"; exit 1; }
mkdir -p $B
for R in /mnt/lfs /root/magi-overlay; do
  mkdir -p $R/usr/bin
  rm -f $R/usr/bin/magi-up $R/usr/bin/maginat-update
  if [ -e $R/usr/bin/magi ] && [ ! -e $B/magi ]; then cp -a $R/usr/bin/magi $B/; fi
  install -m 755 "$D/magi-014b" $R/usr/bin/magi
done
chroot /mnt/lfs /usr/bin/env -i PATH=/usr/bin:/bin bash -c 'command -v magi; magi help | head -4'
echo COMANDI-OK
