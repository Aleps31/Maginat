#!/bin/bash
# Maginat 0.1.4 - passo 4: driver Wi-Fi Broadcom wl compilato per il kernel nuovo e firmato.
# DENTRO la chroot, DOPO "kernel-014.sh costruisci". Rilanciabile.
set -e
exec > >(tee -a /sources/passo4-wl-014.log) 2>&1
V=6.18.63
KEYNAME=chiave-moduli-6.18.58.pem
SERIE_ATTESA=75D66FCA189D46BF3CD92D611627CD5DF195EC28
T=/sources/linux-$V
S=/sources/broadcom-sta-6.17
PKG=/sources/pacchetto-014/root
EX=/usr/lib/modules/$V/extra

[ -d "$T" ] && [ -f "$T/scripts/sign-file" ] || { echo "ERRORE: manca l'albero $T (compilato)"; exit 1; }
[ -f "$T/.config" ] || { echo "ERRORE: manca $T/.config"; exit 1; }
[ -f "/sources/$KEYNAME" ] || { echo "ERRORE: manca /sources/$KEYNAME"; exit 1; }
[ -d "$S/src" ] || { echo "ERRORE: manca $S (sorgenti wl)"; exit 1; }
[ -e /usr/lib/modules/$V/build ] || { echo "ERRORE: manca /usr/lib/modules/$V/build"; exit 1; }

C=$(openssl x509 -inform DER -in $T/certs/signing_key.x509 -noout -serial | cut -d= -f2)
[ "$C" = "$SERIE_ATTESA" ] || { echo "ERRORE: certificato dell'albero diverso da quello atteso ($C)"; exit 1; }

echo "== 1/3 compilazione wl per $V"
cd $S
# il sorgente Broadcom e' vecchio: il kernel tratta gli avvisi come errori (-Werror), qui lo togliamo solo per wl
grep -q -e '^ccflags-y := -Wno-error' Makefile || sed -i 's/^ccflags-y :=$/ccflags-y := -Wno-error/' Makefile
grep -n -e '^ccflags-y :=' Makefile
make KVER=$V objtool=/bin/true clean >/dev/null 2>&1 || true
make KVER=$V objtool=/bin/true
[ -f wl.ko ] || { echo "ERRORE: wl.ko non creato"; exit 1; }
ls -l wl.ko

echo "== 2/3 strip e firma"
strip --strip-debug wl.ko
$T/scripts/sign-file sha512 /sources/$KEYNAME $T/certs/signing_key.x509 wl.ko
tail -c 28 wl.ko | grep -q 'Module signature appended' || { echo "ERRORE: wl.ko non risulta firmato"; exit 1; }
echo "serie che ha firmato wl.ko: $(modinfo -F sig_key wl.ko)"
echo "serie che ha firmato cfg80211: $(modinfo -F sig_key $(find /usr/lib/modules/$V -name 'cfg80211.ko*' | head -1))"
modinfo wl.ko | grep -E '^(filename|version|license|vermagic|depends|description)'
echo "alias PCI nel modulo: $(modinfo -F alias wl.ko | wc -l)"

echo "== 3/3 installazione"
mkdir -p "$PKG$EX" "$EX"
install -m 644 wl.ko "$PKG$EX/wl.ko"
install -m 644 wl.ko "$EX/wl.ko"
depmod -a $V
echo "-- depmod:"; modinfo -k $V -F filename wl
echo
echo "== CONTROLLO =="
ls -l $EX/wl.ko
du -sh $EX/wl.ko
echo PASSO4-FINITO
