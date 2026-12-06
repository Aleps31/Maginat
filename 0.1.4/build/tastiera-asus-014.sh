#!/bin/bash
# Maginat 0.1.4 - driver hid-asus nel kernel 6.18.63 (serve alla tastiera cablata ASUS, Chicony 04f2:1125 "AK1D").
# DENTRO la chroot, PRIMA di "kernel-014.sh firma". Rilanciabile.
V=6.18.63
T=/sources/linux-$V
SERIE_ATTESA=75D66FCA189D46BF3CD92D611627CD5DF195EC28
[ -d /sources ] && [ -f "$T/.config" ] || { echo "ERRORE: lancia questo script dentro la chroot, con l'albero $T compilato"; exit 1; }
exec > >(tee -a /sources/tastiera-asus-014.log) 2>&1
cd "$T" || exit 1
[ -f /sources/config-$V.prima-asus ] || cp .config /sources/config-$V.prima-asus
echo "== prima"
for o in HID_ASUS ASUS_WMI EEEPC_WMI LEDS_CLASS POWER_SUPPLY; do
  printf '%-12s %s\n' "$o" "$(grep -h -e "^CONFIG_$o=" .config || echo 'non attivo')"
done
scripts/config --enable HID_ASUS
make olddefconfig > /dev/null || exit 1
echo "== dopo olddefconfig"
for o in HID_ASUS ASUS_WMI EEEPC_WMI LEDS_CLASS POWER_SUPPLY; do
  printf '%-12s %s\n' "$o" "$(grep -h -e "^CONFIG_$o=" .config || echo 'non attivo')"
done
R=$(grep -h -e '^CONFIG_HID_ASUS=' .config)
[ -n "$R" ] || { echo "ERRORE: HID_ASUS non si e attivato (dipendenze mancanti). Mi fermo."; exit 1; }
echo "inizio compilazione: $(date +%H:%M)"
make -j"$(nproc)" > /sources/log-kernel-asus-$V.txt 2>&1 || { echo "ERRORE nella compilazione, ultime righe:"; tail -n 25 /sources/log-kernel-asus-$V.txt; exit 1; }
echo "compilazione finita: $(date +%H:%M)"
S=$(openssl x509 -inform DER -in certs/signing_key.x509 -noout -serial | cut -d= -f2)
[ "$S" = "$SERIE_ATTESA" ] || { echo "ERRORE: serie del certificato diversa ($S)"; exit 1; }
make INSTALL_MOD_STRIP=1 modules_install > /sources/log-kernel-moduli-asus-$V.txt 2>&1 || { echo "ERRORE nei moduli:"; tail -n 25 /sources/log-kernel-moduli-asus-$V.txt; exit 1; }
cp arch/x86/boot/bzImage /sources/vmlinuz-$V-magi-0.1.non-firmato || exit 1
cp .config /boot/config-$V
cp System.map /boot/System.map-$V
depmod -a $V
echo "== CONTROLLO"
echo "-- risultato: $R"
if [ "$R" = "CONFIG_HID_ASUS=y" ]; then
  [ -f drivers/hid/hid-asus.o ] && echo "hid-asus: incorporato nel kernel (drivers/hid/hid-asus.o presente)"
else
  f=$(modinfo -k $V -F filename hid_asus 2>/dev/null); echo "hid-asus: modulo  ${f#/usr/lib/modules/$V/}"
  echo "firmato da: $(modinfo -F sig_key $f 2>/dev/null)"
  echo "alias 04f2:1125: $(modinfo -k $V -F alias hid_asus 2>/dev/null | grep -i -c 'v000004F2p00001125')"
fi
echo "-- wl ancora al suo posto:"; ls -l /usr/lib/modules/$V/extra/wl.ko 2>&1
ls -l /sources/vmlinuz-$V-magi-0.1.non-firmato
echo "TASTIERA-FINITO: ora esci dalla chroot con exit, poi: /root/lfs-esci.sh e kernel-014.sh firma"
