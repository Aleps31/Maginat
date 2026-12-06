#!/bin/bash
# Maginat 0.1.4 - licenze: microcode AMD (testo dal pacchetto amd64-microcode di Mint), GLU, mesa-demos.
# Da Mint, come root (NON dentro la chroot). Rilanciabile.
LFS=/mnt/lfs
OV=/root/magi-overlay
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: serve root"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot: esci con exit"; exit 1; }
mountpoint -q $LFS || { echo "ERRORE: $LFS non e montato"; exit 1; }
[ -f /usr/share/doc/amd64-microcode/copyright ] || { echo "ERRORE: manca /usr/share/doc/amd64-microcode/copyright"; exit 1; }
for b in $LFS $OV; do
  L=$b/usr/share/licenses
  mkdir -p $L/amd-ucode $L/glu-9.0.3 $L/mesa-demos-9.0.0
  cp -f /usr/share/doc/amd64-microcode/copyright $L/amd-ucode/copyright-amd64-microcode.txt
  if [ -f $L/mesa-25.1.8/SGI-B-2.0 ]; then cp -f $L/mesa-25.1.8/SGI-B-2.0 $L/glu-9.0.3/SGI-B-2.0; else echo "ATTENZIONE: manca SGI-B-2.0 in $L/mesa-25.1.8"; fi
  cat > $L/glu-9.0.3/LEGGIMI.txt <<'EOF'
GLU 9.0.3 (libreria OpenGL Utility): licenza SGI Free Software License B, versione 2.0 (testo in SGI-B-2.0).
GLU 9.0.3 (OpenGL Utility library): SGI Free Software License B, version 2.0 (text in SGI-B-2.0).
GLU 9.0.3 (biblioteca OpenGL Utility): SGI Free Software License B, version 2.0 (texto en SGI-B-2.0).
EOF
  cat > $L/mesa-demos-9.0.0/LEGGIMI.txt <<'EOF'
mesa-demos 9.0.0: il pacchetto non ha un file di licenza unico; la licenza e scritta nelle intestazioni dei singoli file
sorgente (in prevalenza MIT, con altre licenze permissive). Sorgente: maginat-0.1.4-sources.tar.
mesa-demos 9.0.0: the package has no single license file; the license is written in the headers of the individual source
files (mostly MIT, plus other permissive licenses). Source: maginat-0.1.4-sources.tar.
mesa-demos 9.0.0: el paquete no tiene un archivo de licencia unico; la licencia esta en las cabeceras de cada archivo
fuente (en su mayoria MIT, mas otras licencias permisivas). Fuente: maginat-0.1.4-sources.tar.
EOF
done
echo "amd-ucode:  $(ls $LFS/usr/share/licenses/amd-ucode | tr '\n' ' ')"
echo "glu-9.0.3:  $(ls $LFS/usr/share/licenses/glu-9.0.3 | tr '\n' ' ')"
echo "mesa-demos: $(ls $LFS/usr/share/licenses/mesa-demos-9.0.0 | tr '\n' ' ')"
echo "-- testo della licenza AMD (righe 28-60 del file copyright):"
sed -n '28,60p' /usr/share/doc/amd64-microcode/copyright
echo "LICENZE-ESTRAI2-FINITO"
