#!/bin/bash
# Maginat 0.1.4 - driver extra per PC recenti nel kernel 6.18.63 (ricompila solo i moduli nuovi).
# DENTRO la chroot, DOPO "kernel-014.sh costruisci" e PRIMA di "kernel-014.sh firma". Rilanciabile.
V=6.18.63
T=/sources/linux-$V
[ -d /sources ] && [ -f "$T/.config" ] || { echo "ERRORE: lancia questo script dentro la chroot, con l'albero $T compilato"; exit 1; }
exec > >(tee -a /sources/driver-nuovi-014.log) 2>&1
cd "$T" || exit 1
[ -f /sources/config-$V.prima-driver ] || cp .config /sources/config-$V.prima-driver
OPZ="AMD_PMC AMD_PMF INTEL_THC_HID SND_SOC_AMD_ACP_COMMON SND_SOC_AMD_ACP_PCI SND_SOC_AMD_ACP6x SND_SOC_AMD_RPL_ACP6x SND_SOC_AMD_YC_MACH SND_SOC_AMD_PS SND_SOC_AMD_PS_MACH SND_SOC_AMD_ACP63_TOPLEVEL SND_SOC_AMD_ACP70 SND_SOC_AMD_SOF_MACH"
for o in $OPZ; do scripts/config --module $o; done
make olddefconfig > /dev/null || exit 1
echo "== opzioni dopo olddefconfig (m = attivata come modulo)"
for o in $OPZ; do
  r=$(grep -h -e "^CONFIG_$o=" .config)
  printf '%-34s %s\n' "$o" "${r:-non disponibile/non attivabile}"
done
echo "inizio compilazione: $(date +%H:%M)"
make -j"$(nproc)" > /sources/log-kernel-driver-$V.txt 2>&1 || { echo "ERRORE nella compilazione, ultime righe:"; tail -n 25 /sources/log-kernel-driver-$V.txt; exit 1; }
echo "compilazione finita: $(date +%H:%M)"
S=$(openssl x509 -inform DER -in certs/signing_key.x509 -noout -serial | cut -d= -f2)
[ "$S" = "75D66FCA189D46BF3CD92D611627CD5DF195EC28" ] || { echo "ERRORE: serie del certificato diversa ($S)"; exit 1; }
make INSTALL_MOD_STRIP=1 modules_install > /sources/log-kernel-moduli-driver-$V.txt 2>&1 || { echo "ERRORE nei moduli:"; tail -n 25 /sources/log-kernel-moduli-driver-$V.txt; exit 1; }
cp arch/x86/boot/bzImage /sources/vmlinuz-$V-magi-0.1.non-firmato || exit 1
cp .config /boot/config-$V
cp System.map /boot/System.map-$V
depmod -a $V
echo "-- moduli nuovi installati:"
for m in amd_pmc amd_pmf intel_quicki2c intel_quickspi snd_pci_acp6x snd_acp_pci snd_pci_ps snd_soc_acp6x_mach snd_soc_acp_yc_mach; do
  f=$(modinfo -k $V -F filename $m 2>/dev/null); [ -n "$f" ] && echo "  $m  ->  ${f#/usr/lib/modules/$V/}"
done
echo "-- firmati da: $(modinfo -F sig_key $(find /lib/modules/$V -name 'amd_pmc.ko*' | head -1) 2>/dev/null)"
du -sh /lib/modules/$V
echo DRIVER-FINITO
