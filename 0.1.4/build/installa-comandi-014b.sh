#!/bin/bash
# Installa il comando "magi-up" (aggiornamenti da terminale) nell'immagine e nell'overlay
set -e
D=/home/alessandropisanu/Scaricati/Maginat/v0.1.4
B=/root/backup-comandi-014
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
if [ "$1" = ripristina ]; then
  for R in /mnt/lfs /root/magi-overlay; do rm -f $R/usr/bin/magi-up $R/usr/bin/maginat-update $R/usr/bin/magi-pkg $R/usr/bin/maginat-aggiorna-sistema; done
  echo RIPRISTINATO; exit 0
fi
[ -f "$D/magi-up-014" ] || { echo "ERRORE: manca $D/magi-up-014"; exit 1; }
[ -x /mnt/lfs/usr/sbin/maginat-aggiorna-sistema ] || { echo "ERRORE: immagine non montata o file mancante"; exit 1; }
mkdir -p $B
for R in /mnt/lfs /root/magi-overlay; do
  mkdir -p $R/usr/bin; rm -f $R/usr/bin/maginat-update
  [ -e $R/usr/bin/magi-up ] && cp -a $R/usr/bin/magi-up $B/ || true
  install -m 755 "$D/magi-up-014" $R/usr/bin/magi-up
  for c in magi-pkg maginat-aggiorna-sistema; do
    [ -e $R/usr/bin/$c ] || ln -s ../sbin/$c $R/usr/bin/$c
  done
done
chroot /mnt/lfs /usr/bin/env -i PATH=/usr/bin:/bin bash -c 'command -v magi-up magi-pkg maginat-aggiorna-sistema; magi-up help | head -3'
echo COMANDI-OK
