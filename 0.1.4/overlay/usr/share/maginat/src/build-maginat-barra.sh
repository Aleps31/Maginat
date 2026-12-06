#!/bin/bash
# Compila il plugin del pannello "Indicatori di Maginat" (libmaginat-barra.so) dai sorgenti in /usr/share/maginat/src
set -e
SRC=${SRC:-/usr/share/maginat/src}
OUT=${OUT:-/usr/lib/xfce4/panel/plugins/libmaginat-barra.so}
B=$(mktemp -d)
cd "$B"
for par in battery:batt bluetooth:bt volume:vol lum:lum usb:usb icone:icone stampante:stamp rete:rete; do
  nome=${par%%:*}
  pre=${par##*:}
  f="$SRC/maginat-$nome-tray.c"
  [ -f "$f" ] || { echo "manca $f"; exit 1; }
  sed -e "s/^int main(/int ${pre}_main(/" -e '/^[[:space:]]*gtk_main();[[:space:]]*$/d' "$f" > "$pre.c"
  [ "$(grep -c "^int ${pre}_main(" "$pre.c")" = 1 ] || { echo "main non trovato in $nome"; exit 1; }
  ! grep -q "gtk_main();" "$pre.c" || { echo "gtk_main ancora presente in $nome"; exit 1; }
done
CF="$(pkg-config --cflags gtk+-3.0 gio-2.0)"
for u in batt bt vol lum usb icone stamp rete; do
  gcc -w -fPIC -O2 -include "$SRC/maginat-barra.h" -I"$SRC" -c "$u.c" -o "$u.o" $CF
done
gcc -w -fPIC -O2 -include "$SRC/maginat-barra.h" -I"$SRC" -c "$SRC/maginat-widget.c" -o wid.o $CF
gcc -w -fPIC -O2 -I"$SRC" -c "$SRC/maginat-barra-plugin.c" -o plugin.o $CF $(pkg-config --cflags libxfce4panel-2.0)
mkdir -p "$(dirname "$OUT")"
gcc -shared -s -o "$OUT" plugin.o batt.o bt.o vol.o lum.o usb.o icone.o stamp.o rete.o wid.o $(pkg-config --libs gtk+-3.0 gio-2.0 libxfce4panel-2.0) -lm
for n in volume luminosita bluetooth batteria widget stampante rete; do ln -sf "$(basename "$OUT")" "$(dirname "$OUT")/libmaginat-$n.so"; done
echo "creato $OUT ($(du -k "$OUT" | cut -f1) KB)"
rm -rf "$B"
