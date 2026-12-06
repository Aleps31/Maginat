#!/bin/bash
# Maginat 0.1.4 - passo 1: VA-API, VDPAU e Vulkan (radv per AMD, anv per Intel).
# Da lanciare DENTRO il chroot (/root/lfs-entra.sh). Rilanciabile.
# Uso:  bash passo1-video-vulkan-014.sh        (parte dall'inizio)
#       DA=5 bash passo1-video-vulkan-014.sh   (riparte dal passo 5, senza rifare i precedenti)
# Ogni pacchetto viene installato prima in una cartella di raccolta (DESTDIR) e poi copiato in /:
# la cartella di raccolta servirà per l'aggiornamento firmato di William.
set -e
exec > >(tee -a /sources/passo1-014.log) 2>&1
DA=${DA:-1}

cd /sources
for f in libva-2.22.0.tar.bz2 libva-utils-2.22.0.tar.bz2 libvdpau-1.5.tar.bz2 \
         Vulkan-Headers-1.4.321.tar.gz Vulkan-Loader-1.4.321.tar.gz glslang-15.4.0.tar.gz mesa-25.1.8.tar.xz; do
  [ -f "$f" ] || { echo "MANCA /sources/$f"; exit 1; }
done

PKG=/sources/pacchetto-014/root
if [ "$DA" -le 1 ]; then
  rm -rf /sources/pacchetto-014
fi
mkdir -p "$PKG"

if [ ! -f /sources/backup-mesa-prima-014.tar ]; then
  # copia di sicurezza di Mesa attuale (per tornare indietro): solo la prima volta
  tar cf /sources/backup-mesa-prima-014.tar /usr/lib/dri /usr/lib/libgallium* /usr/lib/libGL* \
    /usr/lib/libEGL* /usr/lib/libgbm* /usr/lib/libglapi* 2>/dev/null || true
fi
echo "== backup Mesa: $(du -h /sources/backup-mesa-prima-014.tar | cut -f1)"

installa() { # installa la cartella di raccolta nel sistema
  cp -a "$PKG"/. /
  ldconfig
}

if [ "$DA" -le 1 ]; then
echo "== 1/7 libva"
rm -rf libva-2.22.0; tar xf libva-2.22.0.tar.bz2; cd libva-2.22.0
mkdir build; cd build
meson setup .. --prefix=/usr --buildtype=release
ninja
DESTDIR=$PKG ninja install
installa; cd /sources
fi

if [ "$DA" -le 2 ]; then
echo "== 2/7 libvdpau"
rm -rf libvdpau-1.5; tar xf libvdpau-1.5.tar.bz2; cd libvdpau-1.5
mkdir build; cd build
meson setup .. --prefix=/usr --buildtype=release
ninja
DESTDIR=$PKG ninja install
installa; cd /sources
fi

if [ "$DA" -le 3 ]; then
echo "== 3/7 Vulkan-Headers"
rm -rf Vulkan-Headers-1.4.321; tar xf Vulkan-Headers-1.4.321.tar.gz; cd Vulkan-Headers-1.4.321
mkdir build; cd build
cmake -D CMAKE_INSTALL_PREFIX=/usr -G Ninja ..
DESTDIR=$PKG ninja install
installa; cd /sources
fi

if [ "$DA" -le 4 ]; then
echo "== 4/7 Vulkan-Loader"
rm -rf Vulkan-Loader-1.4.321; tar xf Vulkan-Loader-1.4.321.tar.gz; cd Vulkan-Loader-1.4.321
mkdir build; cd build
cmake -D CMAKE_INSTALL_PREFIX=/usr -D CMAKE_INSTALL_SYSCONFDIR=/etc -D CMAKE_INSTALL_DATADIR=/share \
      -D CMAKE_SKIP_INSTALL_RPATH=ON -D BUILD_WSI_WAYLAND_SUPPORT=OFF -D BUILD_TESTS=OFF \
      -D FALLBACK_DATA_DIRS=/usr/local/share:/usr/share -G Ninja ..
ninja
DESTDIR=$PKG ninja install
installa; cd /sources
fi

if [ "$DA" -le 5 ]; then
echo "== 5/7 glslang (serve a Mesa per Vulkan)"
rm -rf glslang-15.4.0; tar xf glslang-15.4.0.tar.gz; cd glslang-15.4.0
mkdir build; cd build
cmake -D CMAKE_INSTALL_PREFIX=/usr -D CMAKE_BUILD_TYPE=Release -D ALLOW_EXTERNAL_SPIRV_TOOLS=ON \
      -D BUILD_SHARED_LIBS=ON -D GLSLANG_TESTS=OFF -G Ninja ..
ninja
DESTDIR=$PKG ninja install
installa; cd /sources
fi

if [ "$DA" -le 6 ]; then
echo "== 6/7 Mesa 25.1.8 (con VA-API, VDPAU, Vulkan radv e anv): è la parte lunga"
rm -rf mesa-25.1.8; tar xf mesa-25.1.8.tar.xz; cd mesa-25.1.8
mkdir build; cd build
meson setup .. --prefix=/usr --buildtype=release -D platforms=x11 \
  -D gallium-drivers=iris,crocus,i915,r300,r600,radeonsi,nouveau,virgl,svga,llvmpipe,softpipe \
  -D vulkan-drivers=amd,intel -D gallium-va=enabled -D gallium-vdpau=enabled -D video-codecs=all \
  -D valgrind=disabled -D libunwind=disabled -D glvnd=disabled -D gles1=enabled -D gles2=enabled -D llvm=enabled
ninja
DESTDIR=$PKG ninja install
installa; cd /sources
fi

if [ "$DA" -le 7 ]; then
echo "== 7/7 libva-utils (vainfo)"
rm -rf libva-utils-2.22.0; tar xf libva-utils-2.22.0.tar.bz2; cd libva-utils-2.22.0
if [ -f meson.build ]; then
  mkdir build; cd build
  meson setup .. --prefix=/usr --buildtype=release
  ninja
  DESTDIR=$PKG ninja install
else
  ./configure --prefix=/usr
  make
  make DESTDIR=$PKG install
fi
installa; cd /sources
fi

echo
echo "== CONTROLLO =="
echo "-- driver video VA-API:";  ls /usr/lib/dri | grep -E "drv_video" || echo "NESSUNO"
echo "-- VDPAU:";                ls /usr/lib/vdpau 2>/dev/null || echo "NESSUNO"
echo "-- Vulkan (icd):";         ls /usr/share/vulkan/icd.d 2>/dev/null || echo "NESSUNO"
echo "-- libvulkan:";            ls /usr/lib/libvulkan* 2>/dev/null || echo "NESSUNO"
echo "-- vainfo:";               ls /usr/bin/vainfo 2>/dev/null || echo "NESSUNO"
echo "-- driver OpenGL ancora presenti:"; ls /usr/lib/dri | grep -E "radeonsi_dri|iris_dri"
tar -C "$PKG" -cf /sources/pacchetto-014-video-vulkan.tar .
echo "File del pacchetto: $(tar -tf /sources/pacchetto-014-video-vulkan.tar | wc -l)  Dimensione: $(du -h /sources/pacchetto-014-video-vulkan.tar | cut -f1)"
echo PASSO1-FINITO
