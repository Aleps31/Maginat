#!/bin/bash
# Prova dell'INSTALLAZIONE di Maginat 0.1.4 su un disco virtuale (UEFI + Secure Boot). Da utente normale, NON root.
#   bash qemu-installa-014.sh installa   -> avvia la ISO con il disco virtuale vuoto (poi fai "Installa Maginat", disco intero)
#   bash qemu-installa-014.sh disco      -> avvia SOLO dal disco virtuale (dopo l'installazione)
#   bash qemu-installa-014.sh nuovo      -> cancella il disco virtuale e riparte da zero
Q=/home/alessandropisanu/Scaricati/Maginat/qemu
ISO=/home/alessandropisanu/Scaricati/Maginat/v0.1.4/maginat-0.1.4.iso
DISK=$Q/disco-014.qcow2
VARS=$Q/disco-014-vars.fd
mkdir -p "$Q"
case "$1" in
nuovo) rm -f "$DISK" "$VARS"; echo "Disco virtuale cancellato."; exit 0;;
installa|disco) ;;
*) echo "uso: bash $0 installa | disco | nuovo"; exit 1;;
esac
[ -f "$DISK" ] || qemu-img create -f qcow2 "$DISK" 25G
[ -f "$VARS" ] || cp /usr/share/OVMF/OVMF_VARS_4M.ms.fd "$VARS"
CD=(-drive file="$ISO",if=none,id=cd0,media=cdrom,readonly=on -device ide-cd,drive=cd0,bootindex=0)
[ "$1" = disco ] && CD=()
exec qemu-system-x86_64 -enable-kvm -cpu host -m 4096 -smp 2 \
  -machine q35,smm=on -global driver=cfi.pflash01,property=secure,value=on \
  -drive if=pflash,format=raw,unit=0,file=/usr/share/OVMF/OVMF_CODE_4M.secboot.fd,readonly=on \
  -drive if=pflash,format=raw,unit=1,file="$VARS" \
  "${CD[@]}" -drive file="$DISK",if=virtio,format=qcow2 \
  -display gtk,zoom-to-fit=on -vga std
