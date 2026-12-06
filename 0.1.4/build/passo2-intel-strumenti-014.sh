#!/bin/bash
# Maginat 0.1.4 - passo 2: driver video Intel (VA-API), strumenti di prova Vulkan e OpenGL.
# Da lanciare DENTRO il chroot (/root/lfs-entra.sh), dopo il passo 1. Rilanciabile.
# Uso:  bash passo2-intel-strumenti-014.sh        (dall'inizio)
#       DA=3 bash passo2-intel-strumenti-014.sh   (riparte dal passo 3)
# Installa in /sources/pacchetto-014/root (stessa cartella di raccolta del passo 1) e poi in /.
set -e
exec > >(tee -a /sources/passo2-014.log) 2>&1
DA=${DA:-1}

cd /sources
for f in gmmlib-22.8.1.tar.gz intel-media-25.2.6.tar.gz Vulkan-Tools-1.4.321.tar.gz mesa-demos-9.0.0.tar.xz; do
  [ -f "$f" ] || { echo "MANCA /sources/$f"; exit 1; }
done
echo "== spazio libero: $(df -h / | tail -1 | awk '{print $4}')"

PKG=/sources/pacchetto-014/root
mkdir -p "$PKG"

installa() {
  cp -a "$PKG"/. /
  ldconfig
}

if [ "$DA" -le 1 ]; then
echo "== 1/4 gmmlib (libreria per il driver video Intel)"
rm -rf gmmlib-intel-gmmlib-22.8.1; tar xf gmmlib-22.8.1.tar.gz; cd gmmlib-intel-gmmlib-22.8.1
mkdir build; cd build
cmake -D CMAKE_POLICY_VERSION_MINIMUM=3.5 -D CMAKE_INSTALL_PREFIX=/usr -D CMAKE_BUILD_TYPE=Release -D RUN_TEST_SUITE=OFF -W no-dev -G Ninja ..
ninja
DESTDIR=$PKG ninja install
installa; cd /sources
fi

if [ "$DA" -le 2 ]; then
echo "== 2/4 intel-media-driver (driver video Intel iHD): è la parte lunga"
rm -rf media-driver-intel-media-25.2.6; tar xf intel-media-25.2.6.tar.gz; cd media-driver-intel-media-25.2.6
mkdir build; cd build
cmake -D CMAKE_POLICY_VERSION_MINIMUM=3.5 -D CMAKE_INSTALL_PREFIX=/usr -D CMAKE_BUILD_TYPE=Release -D INSTALL_DRIVER_SYSCONF=OFF \
      -D MEDIA_RUN_TEST_SUITE=OFF -W no-dev -G Ninja ..
ninja
DESTDIR=$PKG ninja install
installa; cd /sources
fi

if [ "$DA" -le 3 ]; then
echo "== 3/4 Vulkan-Tools (vulkaninfo, vkcube)"
rm -rf Vulkan-Tools-1.4.321; tar xf Vulkan-Tools-1.4.321.tar.gz; cd Vulkan-Tools-1.4.321
mkdir build; cd build
cmake -D CMAKE_POLICY_VERSION_MINIMUM=3.5 -D CMAKE_INSTALL_PREFIX=/usr -D CMAKE_BUILD_TYPE=Release -D CMAKE_SKIP_INSTALL_RPATH=ON \
      -D BUILD_WSI_WAYLAND_SUPPORT=OFF -G Ninja ..
ninja
DESTDIR=$PKG ninja install
installa; cd /sources
fi

if [ "$DA" -le 4 ]; then
echo "== 4/4 mesa-demos (glxinfo, glxgears)"
rm -rf mesa-demos-9.0.0; tar xf mesa-demos-9.0.0.tar.xz; cd mesa-demos-9.0.0
mkdir build; cd build
meson setup .. --prefix=/usr --buildtype=release -D wayland=disabled -D with-system-data-files=true
ninja
DESTDIR=$PKG ninja install
installa; cd /sources
fi

echo
echo "== CONTROLLO =="
echo "-- driver video Intel (iHD):"; ls /usr/lib/dri | grep -E "iHD" || echo "NESSUNO"
echo "-- libigdgmm:";               ls /usr/lib/libigdgmm* 2>/dev/null || echo "NESSUNO"
echo "-- vulkaninfo / vkcube:";     ls /usr/bin/vulkaninfo /usr/bin/vkcube 2>&1 | sed 's/^ls: //'
echo "-- glxinfo / glxgears:";      ls /usr/bin/glxinfo /usr/bin/glxgears 2>&1 | sed 's/^ls: //'
echo "-- spazio libero: $(df -h / | tail -1 | awk '{print $4}')"
tar -C "$PKG" -cf /sources/pacchetto-014-video-vulkan.tar .
echo "File del pacchetto: $(tar -tf /sources/pacchetto-014-video-vulkan.tar | wc -l)  Dimensione: $(du -h /sources/pacchetto-014-video-vulkan.tar | cut -f1)"
echo PASSO2-FINITO
