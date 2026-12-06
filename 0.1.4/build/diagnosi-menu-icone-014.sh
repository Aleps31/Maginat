#!/bin/bash
# Maginat 0.1.4 - SOLA LETTURA: raccoglie css dei menu, icone usate da xfdesktop e dalla schermata di blocco. Scrive solo il file di testo qui sotto.
O=/home/alessandropisanu/Scaricati/Maginat/v0.1.4/lavoro/diagnosi-menu-icone-014.txt
L=/mnt/lfs
mountpoint -q $L || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
{
echo "== gtk.css (sistema)"; cat $L/etc/gtk-3.0/gtk.css 2>/dev/null
echo; echo "== gtk.css (skel)"; cat $L/etc/skel/.config/gtk-3.0/gtk.css 2>/dev/null
echo; echo "== settings.ini"; cat $L/etc/gtk-3.0/settings.ini 2>/dev/null
echo; echo "== xsettings"; cat $L/etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml 2>/dev/null
echo; echo "== lightdm"; for f in $L/etc/lightdm/*.conf $L/etc/lightdm/*.conf.d/*; do [ -f "$f" ] && { echo "-- $f"; grep -v '^#' "$f" | grep -v '^$'; }; done
echo; echo "== temi icone"; ls $L/usr/share/icons
echo; echo "== nomi icona in xfdesktop"
for f in $L/usr/bin/xfdesktop $L/usr/lib/libxfdesktop*.so* ; do [ -f "$f" ] && strings -n 5 "$f" | grep -E '^(preferences|text-html|emblem|application-x|folder|document|edit|utilities|window|view|applications|system|list|go|insert)[a-z0-9-]*$' | sort -u | sed "s#^#$(basename $f): #"; done
echo; echo "== dove esistono le icone cercate (temi)"
for n in preferences-desktop-wallpaper text-html emblem-web emblem-symbolic-link insert-link application-x-executable folder-new document-new edit-paste utilities-terminal window-new view-sort-ascending view-grid applications-other preferences-desktop-accessibility preferences-desktop-accessibility-symbolic system-shutdown system-shutdown-symbolic input-keyboard-symbolic; do
  t=$(find $L/usr/share/icons -name "$n.png" -o -name "$n.svg" 2>/dev/null | sed "s#$L/usr/share/icons/##; s#/.*##" | sort | uniq -c | tr '\n' ' ')
  echo "$n -> ${t:-NESSUNA}"
done
} > "$O" 2>&1
chown alessandropisanu:alessandropisanu "$O"
wc -c "$O"; echo FATTO-DIAGNOSI
