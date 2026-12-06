#!/bin/bash
# Maginat 0.1.4 - SOLA LETTURA: elenca le icone usate dai programmi e quali mancano nel tema nuoveXT2/hicolor. Scrive solo il file di testo qui sotto.
O=/home/alessandropisanu/Scaricati/Maginat/v0.1.4/lavoro/audit-icone-014.txt
L=/mnt/lfs
mountpoint -q $L || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
PFX='^(accessories|applications|audio|application|dialog|document|drive|edit|emblem|folder|format|go|help|image|input|insert|list|mail|media|network|office|preferences|process|system|text|user|utilities|view|window|zoom|object|find|bookmark|appointment|contact|edit|computer|camera|printer|scanner|video|weather|start|stock|gtk|xfce4|org\.xfce|thunar|xfdesktop|xfwm4|xfce)[a-z0-9.-]*$'
# elenco dei nomi esistenti nei temi (una volta sola)
find $L/usr/share/icons/nuoveXT2 $L/usr/share/icons/hicolor $L/usr/share/icons/Maginat \( -name '*.png' -o -name '*.svg' -o -name '*.xpm' \) 2>/dev/null | sed 's#.*/##; s#\.[a-z]*$##' | sort -u > /tmp/icone-esistenti.txt
{
echo "== file gtk.css e regole menu"
grep -rl "maginat-menu-chiaro" $L/etc $L/home $L/root $L/usr/bin $L/usr/sbin $L/usr/share/maginat 2>/dev/null
find $L/home $L/etc/skel $L/root -name gtk.css 2>/dev/null
ls $L/usr/lib/libgtk-3.so.0.* 2>/dev/null
echo; echo "== badge/sessione nella schermata di login"
find $L/usr $L/etc -name '*badge*' 2>/dev/null | head
strings $L/usr/sbin/lightdm-gtk-greeter 2>/dev/null | grep -i badge | head
echo; echo "== icone MANCANTI per programma (nome icona -> non esiste in nuoveXT2/hicolor/Maginat)"
for b in xfdesktop thunar xfce4-panel xfce4-appfinder xfce4-settings-manager xfce4-session xfce4-power-manager xfce4-taskmanager xfce4-screenshooter xfce4-terminal mousepad ristretto parole lightdm-gtk-greeter xfce4-notifyd xfwm4 xfce4-settings-editor xfce4-appearance-settings xfce4-display-settings; do
  p=$(ls $L/usr/bin/$b $L/usr/sbin/$b 2>/dev/null | head -1); [ -n "$p" ] || continue
  strings -n 5 "$p" 2>/dev/null | grep -E "$PFX" | sort -u | while read n; do grep -qxF "$n" /tmp/icone-esistenti.txt || echo "$b: $n"; done
done
for lib in $L/usr/lib/libxfdesktop*.so* $L/usr/lib/libthunar*.so* $L/usr/lib/libxfce4panel*.so* $L/usr/lib/thunarx-3/*.so $L/usr/lib/xfce4/panel/plugins/*.so; do
  [ -f "$lib" ] || continue
  strings -n 5 "$lib" 2>/dev/null | grep -E "$PFX" | sort -u | while read n; do grep -qxF "$n" /tmp/icone-esistenti.txt || echo "$(basename $lib): $n"; done
done
echo; echo "== Icon= senza file (desktop e directory)"
for f in $L/usr/share/applications/*.desktop $L/usr/share/desktop-directories/*.directory $L/etc/xdg/menus/*.menu; do
  [ -f "$f" ] || continue
  grep -h '^Icon=' "$f" | sed 's/^Icon=//' | while read n; do case "$n" in /*) [ -e "$L$n" ] || echo "$(basename $f): $n (file assente)";; *) grep -qxF "$n" /tmp/icone-esistenti.txt || echo "$(basename $f): $n";; esac; done
done
} > "$O" 2>&1
chown alessandropisanu:alessandropisanu "$O"; rm -f /tmp/icone-esistenti.txt
wc -l "$O"; echo FATTO-AUDIT
