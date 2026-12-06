#!/bin/bash
# Maginat 0.1.4 - scarica le icone ufficiali dei programmi del Negozio da Flathub (40x40) e le mette in immagine e overlay.
# Da ROOT, FUORI dalla chroot, con internet. Rilanciabile: le icone gia' scaricate non si riscaricano.
set -e
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || { echo "ERRORE: /mnt/lfs non e montato"; exit 1; }
python3 -c "import PIL" 2>/dev/null || { echo "installo python3-pil..."; apt-get install -y python3-pil >/dev/null 2>&1 || true; }
python3 -c "import PIL" 2>/dev/null || { echo "ERRORE: manca python3-pil (sudo apt install python3-pil)"; exit 1; }
C=/root/store-icone-014; mkdir -p "$C"
python3 - "$C" <<'PY'
import sys, os, io, urllib.request
from PIL import Image
c = sys.argv[1]
ids = """org.mozilla.firefox
org.torproject.torbrowser-launcher
org.chromium.Chromium
org.mozilla.Thunderbird
com.brave.Browser
com.google.Chrome
com.vivaldi.Vivaldi
io.gitlab.librewolf-community
app.zen_browser.zen
com.protonvpn.www
org.telegram.desktop
org.signal.Signal
com.discordapp.Discord
com.slack.Slack
us.zoom.Zoom
im.riot.Riot
org.qbittorrent.qBittorrent
com.transmissionbt.Transmission
org.libreoffice.LibreOffice
org.onlyoffice.desktopeditors
org.kde.okular
org.gnome.Calculator
com.github.johnfactotum.Foliate
com.calibre_ebook.calibre
net.cozic.joplin_desktop
com.github.xournalpp.xournalpp
md.obsidian.Obsidian
org.gimp.GIMP
org.inkscape.Inkscape
org.kde.krita
org.blender.Blender
com.github.PintaProject.Pinta
org.darktable.Darktable
org.videolan.VLC
tv.kodi.Kodi
org.audacityteam.Audacity
com.spotify.Client
org.strawberrymusicplayer.strawberry
org.kde.kdenlive
com.obsproject.Studio
org.shotcut.Shotcut
fr.handbrake.ghb
com.valvesoftware.Steam
net.lutris.Lutris
com.usebottles.bottles
org.libretro.RetroArch
com.heroicgameslauncher.hgl
org.prismlauncher.PrismLauncher
net.supertuxkart.SuperTuxKart
com.play0ad.zeroad
net.ankiweb.Anki
org.zotero.Zotero
org.geogebra.GeoGebra
org.stellarium.Stellarium
com.bitwarden.desktop
org.keepassxc.KeePassXC
com.github.tchx84.Flatseal
io.missioncenter.MissionCenter
org.remmina.Remmina
org.gnome.World.PikaBackup
com.visualstudio.code
org.godotengine.Godot
io.github.flattool.Warehouse""".split()
ok = mancano = 0
for i in ids:
    out = os.path.join(c, i + ".png")
    if os.path.exists(out):
        ok += 1; continue
    img = None
    for sz in ("128x128", "64x64"):
        try:
            d = urllib.request.urlopen("https://dl.flathub.org/repo/appstream/x86_64/icons/%s/%s.png" % (sz, i), timeout=20).read()
            img = Image.open(io.BytesIO(d)).convert("RGBA"); break
        except Exception:
            pass
    if img is None:
        print("  senza icona:", i); mancano += 1; continue
    img.resize((40, 40), Image.LANCZOS).save(out); ok += 1
print("icone pronte: %d, mancanti: %d" % (ok, mancano))
PY
for R in /mnt/lfs /root/magi-overlay; do
  mkdir -p $R/usr/share/maginat/store-icons
  cp -p "$C"/*.png $R/usr/share/maginat/store-icons/
  chmod 644 $R/usr/share/maginat/store-icons/*.png
  echo "$R: $(ls $R/usr/share/maginat/store-icons | wc -l) icone, $(du -sk $R/usr/share/maginat/store-icons | cut -f1) KB"
done
echo FATTO-ICONE-NEGOZIO
