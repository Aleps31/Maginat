#!/bin/bash
# Maginat 0.1.4 - plugin GStreamer per PulseAudio (pulsesink/pulsesrc): senza, Parole non ha audio con PulseAudio acceso.
# DENTRO la chroot. Ricompila gst-plugins-good 1.26.5 (stessa versione) con -Dpulse=enabled. Rilanciabile.
#   bash /sources/gst-pulse-014.sh
# Backup dei plugin attuali: /sources/gst-plugins-good-prima-pulse.tar
V=1.26.5
S=/sources
[ -d "$S" ] && [ -f "$S/gst-plugins-good-$V.tar.xz" ] || { echo "ERRORE: lancialo DENTRO la chroot (serve $S/gst-plugins-good-$V.tar.xz)"; exit 1; }
pkg-config --exists libpulse || { echo "ERRORE: libpulse non trovata (pkg-config)"; exit 1; }
exec > >(tee -a $S/gst-pulse-014.log) 2>&1
echo "== prima: plugin pulse presenti?"; ls /usr/lib/gstreamer-1.0 | grep -i pulse || echo "  (nessuno)"
echo "   plugin totali: $(ls /usr/lib/gstreamer-1.0 | wc -l)"
[ -f $S/gst-plugins-good-prima-pulse.tar ] || tar -cf $S/gst-plugins-good-prima-pulse.tar -C /usr/lib gstreamer-1.0
echo "backup: $(ls -l $S/gst-plugins-good-prima-pulse.tar | awk '{print $5}') byte"
cd $S && rm -rf gst-plugins-good-$V && tar -xf gst-plugins-good-$V.tar.xz && cd gst-plugins-good-$V || exit 1
mkdir build && cd build
meson setup --prefix=/usr --libdir=lib --buildtype=release -Dexamples=disabled -Dtests=disabled -Dpulse=enabled .. > $S/gst-pulse-meson.log 2>&1 || { echo "ERRORE in meson setup, ultime righe:"; tail -n 25 $S/gst-pulse-meson.log; exit 1; }
grep -i -E "pulse" $S/gst-pulse-meson.log | head -5
echo "compilazione: $(date +%H:%M)"
ninja -j"$(nproc)" > $S/gst-pulse-ninja.log 2>&1 || { echo "ERRORE nella compilazione, ultime righe:"; tail -n 25 $S/gst-pulse-ninja.log; exit 1; }
ninja install > $S/gst-pulse-install.log 2>&1 || { echo "ERRORE nell'installazione:"; tail -n 25 $S/gst-pulse-install.log; exit 1; }
echo "finita: $(date +%H:%M)"
echo "== dopo"
ls /usr/lib/gstreamer-1.0 | grep -i pulse || { echo "ERRORE: il plugin pulse NON c'e"; exit 1; }
echo "   plugin totali: $(ls /usr/lib/gstreamer-1.0 | wc -l)"
rm -rf /root/.cache/gstreamer-1.0 2>/dev/null
gst-inspect-1.0 pulsesink 2>&1 | head -4
echo "-- plugin che c'erano prima e ora non ci sono piu (deve essere vuoto):"
tar -tf $S/gst-plugins-good-prima-pulse.tar | grep '\.so$' | sed 's|.*/||' | while read f; do [ -f /usr/lib/gstreamer-1.0/$f ] || echo "  MANCA $f"; done
echo "GST-PULSE-FINITO: ora esci dalla chroot con exit e poi /root/lfs-esci.sh"
