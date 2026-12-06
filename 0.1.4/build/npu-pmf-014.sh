#!/bin/bash
# Maginat 0.1.4 - kernel 6.18.63: driver NPU (Intel ivpu, AMD amdxdna) e AMD PMF (con TEE, AMDTEE, AMD_SFH_HID).
# DENTRO la chroot, PRIMA di "kernel-014.sh firma". Rilanciabile.
#   bash npu-pmf-014.sh            VERIFICA: prova le opzioni su una copia, mostra cosa si attiva, NON compila e riporta la configurazione com'era.
#   BUILD=1 bash npu-pmf-014.sh    applica, compila, installa i moduli (poi: exit, /root/lfs-esci.sh, kernel-014.sh firma).
V=6.18.63
T=/sources/linux-$V
SERIE_ATTESA=75D66FCA189D46BF3CD92D611627CD5DF195EC28
[ -d /sources ] && [ -f "$T/.config" ] || { echo "ERRORE: lancia questo script dentro la chroot, con l'albero $T compilato"; exit 1; }
exec > >(tee -a /sources/npu-pmf-014.log) 2>&1
cd "$T" || exit 1
[ -f /sources/config-$V.prima-npupmf ] || cp .config /sources/config-$V.prima-npupmf
OPZ="X86_64 CRYPTO_HW DRM_ACCEL DRM_ACCEL_IVPU DRM_ACCEL_AMDXDNA AMD_IOMMU DRM_SCHED DRM_GEM_SHMEM_HELPER MMU_NOTIFIER TEE AMDTEE CRYPTO_DEV_CCP CRYPTO_DEV_CCP_DD CRYPTO_DEV_SP_PSP AMD_NB AMD_NODE HID AMD_SFH_HID AMD_PMF"
mostra() { for o in $OPZ; do printf '  %-24s %s\n' "$o" "$(grep -h -e "^CONFIG_$o=" .config || echo 'non attivo')"; done; }

echo "== firmware presenti nel sistema"
for d in intel/vpu amdnpu amdtee; do
  n=$(ls /usr/lib/firmware/$d 2>/dev/null | wc -l); printf '  %-14s %s file\n' "$d" "$n"
done
echo "== prima"; mostra
scripts/config --enable DRM_ACCEL
scripts/config --module DRM_ACCEL_IVPU
scripts/config --module DRM_ACCEL_AMDXDNA
scripts/config --enable CRYPTO_HW
scripts/config --module CRYPTO_DEV_CCP
scripts/config --module CRYPTO_DEV_CCP_DD
scripts/config --enable CRYPTO_DEV_SP_PSP
scripts/config --module TEE
scripts/config --module AMDTEE
scripts/config --module AMD_SFH_HID
scripts/config --module AMD_PMF
scripts/config --disable AMD_PMF_DEBUG
make olddefconfig > /dev/null || { echo "ERRORE in olddefconfig"; cp /sources/config-$V.prima-npupmf .config; exit 1; }
echo "== dopo olddefconfig"; mostra
OK=1
for o in DRM_ACCEL_IVPU DRM_ACCEL_AMDXDNA AMDTEE AMD_SFH_HID AMD_PMF; do
  grep -q -E "^CONFIG_$o=(m|y)" .config || { echo "ATTENZIONE: $o NON si e attivato (dipendenze mancanti)"; OK=0; }
done
if [ "$BUILD" != 1 ]; then
  cp /sources/config-$V.prima-npupmf .config
  echo "== VERIFICA FINITA: configurazione riportata com'era. OK=$OK  (per applicare: BUILD=1 bash $0)"
  exit 0
fi
[ $OK = 1 ] || { echo "ERRORE: non tutte le opzioni si sono attivate. Mi fermo (configurazione NON ripristinata: backup in /sources/config-$V.prima-npupmf)."; exit 1; }
echo "inizio compilazione: $(date +%H:%M)"
make -j"$(nproc)" > /sources/log-kernel-npupmf-$V.txt 2>&1 || { echo "ERRORE nella compilazione, ultime righe:"; tail -n 25 /sources/log-kernel-npupmf-$V.txt; exit 1; }
echo "compilazione finita: $(date +%H:%M)"
S=$(openssl x509 -inform DER -in certs/signing_key.x509 -noout -serial | cut -d= -f2)
[ "$S" = "$SERIE_ATTESA" ] || { echo "ERRORE: serie del certificato diversa ($S)"; exit 1; }
make INSTALL_MOD_STRIP=1 modules_install > /sources/log-kernel-moduli-npupmf-$V.txt 2>&1 || { echo "ERRORE nei moduli:"; tail -n 25 /sources/log-kernel-moduli-npupmf-$V.txt; exit 1; }
cp arch/x86/boot/bzImage /sources/vmlinuz-$V-magi-0.1.non-firmato || exit 1
cp .config /boot/config-$V
cp System.map /boot/System.map-$V
depmod -a $V
echo "== CONTROLLO"
for m in intel_vpu amdxdna amdtee amd_sfh amd_pmf; do
  f=$(modinfo -k $V -F filename $m 2>/dev/null)
  if [ -n "$f" ]; then echo "  $m: ${f#/usr/lib/modules/$V/}  firmato da: $(modinfo -k $V -F signer $m 2>/dev/null)"; else echo "  $m: NON TROVATO"; fi
done
echo "-- vermagic (devono coincidere):"
echo "  kernel/modulo nuovo: $(modinfo -k $V -F vermagic amd_pmf 2>/dev/null)"
echo "  wl:                  $(modinfo -F vermagic /usr/lib/modules/$V/extra/wl.ko 2>&1)"
echo "-- wl ancora al suo posto:"; ls -l /usr/lib/modules/$V/extra/wl.ko 2>&1
ls -l /sources/vmlinuz-$V-magi-0.1.non-firmato
echo "NPU-PMF-FINITO: ora esci dalla chroot con exit, poi: /root/lfs-esci.sh e kernel-014.sh firma"
