#!/bin/bash
# Maginat 0.1.4 - aggiunge circa 65 programmi al Negozio (scarica le icone da Flathub; aggiunge solo i programmi che esistono su Flathub)
# Da ROOT, FUORI dalla chroot, con internet. Rilanciabile. "ripristina" rimette il Negozio com'era.
set -e
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
B=/root/backup-negozio-app-014
if [ "$1" = ripristina ]; then
  [ -f $B/maginat-negozio.image ] && cp -p $B/maginat-negozio.image /mnt/lfs/usr/bin/maginat-negozio
  [ -f $B/maginat-negozio.overlay ] && cp -p $B/maginat-negozio.overlay /root/magi-overlay/usr/bin/maginat-negozio
  echo RIPRISTINATO; exit 0
fi
[ -f /mnt/lfs/usr/bin/maginat-negozio ] || { echo "ERRORE: manca /mnt/lfs/usr/bin/maginat-negozio"; exit 1; }
python3 -c "import PIL" 2>/dev/null || { apt-get install -y python3-pil >/dev/null 2>&1 || true; }
python3 -c "import PIL" 2>/dev/null || { echo "ERRORE: manca python3-pil (apt install python3-pil)"; exit 1; }
mkdir -p $B
[ -f $B/maginat-negozio.image ] || cp -p /mnt/lfs/usr/bin/maginat-negozio $B/maginat-negozio.image
[ -f $B/maginat-negozio.overlay ] || cp -p /root/magi-overlay/usr/bin/maginat-negozio $B/maginat-negozio.overlay
C=/root/store-icone-014; mkdir -p "$C"
python3 - "$C" <<'PY'
import sys, os, io, json, urllib.request, py_compile, shutil
from PIL import Image
c = sys.argv[1]
# (nome, id, categoria, it, en, es)
NUOVE = [
 ("FileZilla", "org.filezillaproject.Filezilla", "internet", "Trasferimento file FTP e SFTP", "FTP and SFTP file transfer", "Transferencia de archivos FTP y SFTP"),
 ("Fragments", "de.haeckerfelix.Fragments", "internet", "Torrent semplice e leggero", "Simple, light torrent client", "Cliente torrent simple y ligero"),
 ("Mullvad Browser", "net.mullvad.MullvadBrowser", "internet", "Browser per la privacy", "Privacy browser", "Navegador para la privacidad"),
 ("Nextcloud", "com.nextcloud.desktopclient.nextcloud", "internet", "Sincronizza i tuoi file nel cloud", "Sync your files to the cloud", "Sincroniza tus archivos en la nube"),
 ("Dropbox", "com.dropbox.Client", "internet", "File sincronizzati online", "Files synced online", "Archivos sincronizados en línea"),
 ("Teams for Linux", "com.github.IsmaelMartinez.teams_for_linux", "internet", "Riunioni e chat di lavoro", "Meetings and team chat", "Reuniones y chat de trabajo"),
 ("Tuba", "dev.geopjr.Tuba", "internet", "Client per Mastodon", "Mastodon client", "Cliente para Mastodon"),
 ("Evolution", "org.gnome.Evolution", "internet", "Posta, calendario e contatti", "Mail, calendar and contacts", "Correo, calendario y contactos"),
 ("FreeTube", "io.freetubeapp.FreeTube", "internet", "YouTube senza tracciamento", "YouTube without tracking", "YouTube sin rastreo"),
 ("GnuCash", "org.gnucash.GnuCash", "ufficio", "Contabilità personale e piccole aziende", "Personal and small-business accounting", "Contabilidad personal y de pequeñas empresas"),
 ("Gnumeric", "org.gnome.gnumeric", "ufficio", "Fogli di calcolo leggeri", "Light spreadsheet", "Hoja de cálculo ligera"),
 ("Papers", "org.gnome.Papers", "ufficio", "Lettore di PDF e documenti", "PDF and document viewer", "Lector de PDF y documentos"),
 ("PDF Arranger", "com.github.jeromerobert.pdfarranger", "ufficio", "Unisci, dividi e riordina i PDF", "Merge, split and reorder PDFs", "Une, divide y reordena PDF"),
 ("Logseq", "com.logseq.Logseq", "ufficio", "Appunti a struttura di rete", "Networked, outline-style notes", "Notas en forma de red"),
 ("Zettlr", "com.zettlr.Zettlr", "ufficio", "Scrittura in Markdown per testi lunghi", "Markdown writing for long texts", "Escritura en Markdown para textos largos"),
 ("Scribus", "net.scribus.Scribus", "ufficio", "Impaginazione professionale", "Professional page layout", "Maquetación profesional"),
 ("Apostrophe", "org.gnome.gitlab.somas.Apostrophe", "ufficio", "Editor Markdown semplice", "Simple Markdown editor", "Editor Markdown sencillo"),
 ("Planify", "io.github.alainm23.planify", "ufficio", "Attività e promemoria", "Tasks and reminders", "Tareas y recordatorios"),
 ("digiKam", "org.kde.digikam", "grafica", "Gestione di grandi raccolte di foto", "Manage large photo collections", "Gestión de grandes colecciones de fotos"),
 ("RawTherapee", "com.rawtherapee.RawTherapee", "grafica", "Sviluppo di foto RAW", "RAW photo processing", "Procesado de fotos RAW"),
 ("Drawing", "com.github.maoschanz.drawing", "grafica", "Disegno semplice e veloce", "Quick and simple drawing", "Dibujo sencillo y rápido"),
 ("Flameshot", "org.flameshot.Flameshot", "grafica", "Cattura e annota lo schermo", "Capture and annotate the screen", "Captura y anota la pantalla"),
 ("Rnote", "com.github.flxzt.rnote", "grafica", "Appunti e disegni a mano", "Handwritten notes and sketches", "Notas y dibujos a mano"),
 ("FreeCAD", "org.freecad.FreeCAD", "grafica", "Progettazione 3D", "3D design", "Diseño 3D"),
 ("LibreCAD", "org.librecad.librecad", "grafica", "Disegno tecnico 2D", "2D technical drawing", "Dibujo técnico 2D"),
 ("Shotwell", "org.gnome.Shotwell", "grafica", "Organizza le tue foto", "Organize your photos", "Organiza tus fotos"),
 ("Celluloid", "io.github.celluloid_player.Celluloid", "av", "Lettore video semplice", "Simple video player", "Reproductor de vídeo sencillo"),
 ("mpv", "io.mpv.Mpv", "av", "Lettore video leggero e potente", "Light, powerful video player", "Reproductor de vídeo ligero y potente"),
 ("Rhythmbox", "org.gnome.Rhythmbox3", "av", "Musica e radio", "Music and radio", "Música y radio"),
 ("Amberol", "io.bassi.Amberol", "av", "Lettore musicale minimale", "Minimal music player", "Reproductor de música minimalista"),
 ("LMMS", "io.lmms.LMMS", "av", "Crea musica al computer", "Make music on your computer", "Crea música en tu ordenador"),
 ("MuseScore", "org.musescore.MuseScore", "av", "Scrivi e stampa spartiti", "Write and print sheet music", "Escribe e imprime partituras"),
 ("OpenShot", "org.openshot.OpenShot", "av", "Montaggio video facile", "Easy video editing", "Edición de vídeo fácil"),
 ("Easy Effects", "com.github.wwmm.easyeffects", "av", "Effetti audio per altoparlanti e microfono", "Audio effects for speakers and microphone", "Efectos de audio para altavoces y micrófono"),
 ("Podcasts", "org.gnome.Podcasts", "av", "Ascolta i tuoi podcast", "Listen to your podcasts", "Escucha tus pódcast"),
 ("Parabolic", "org.nickvision.tubeconverter", "av", "Scarica video e audio dal web", "Download video and audio from the web", "Descarga vídeo y audio de la web"),
 ("Xonotic", "org.xonotic.Xonotic", "giochi", "Sparatutto in prima persona", "First-person shooter", "Shooter en primera persona"),
 ("OpenTTD", "org.openttd.OpenTTD", "giochi", "Costruisci la tua rete di trasporti", "Build your transport network", "Construye tu red de transportes"),
 ("Wesnoth", "org.wesnoth.Wesnoth", "giochi", "Strategia a turni fantasy", "Turn-based fantasy strategy", "Estrategia fantástica por turnos"),
 ("SuperTux", "org.supertuxproject.SuperTux", "giochi", "Platform con il pinguino", "Platformer with a penguin", "Plataformas con un pingüino"),
 ("Warzone 2100", "net.wz2100.wz2100", "giochi", "Strategia in tempo reale", "Real-time strategy", "Estrategia en tiempo real"),
 ("Scacchi", "org.gnome.Chess", "giochi", "Gioca a scacchi contro il computer", "Play chess against the computer", "Juega al ajedrez contra el ordenador"),
 ("Sudoku", "org.gnome.Sudoku", "giochi", "Il classico dei numeri", "The classic number puzzle", "El clásico de los números"),
 ("Campo minato", "org.gnome.Mines", "giochi", "Trova le mine", "Find the mines", "Encuentra las minas"),
 ("PPSSPP", "org.ppsspp.PPSSPP", "giochi", "Emulatore PSP", "PSP emulator", "Emulador de PSP"),
 ("Dolphin", "org.DolphinEmu.dolphin-emu", "giochi", "Emulatore GameCube e Wii", "GameCube and Wii emulator", "Emulador de GameCube y Wii"),
 ("ProtonUp-Qt", "net.davidotek.pupgui2", "giochi", "Versioni di Proton per Steam e Lutris", "Proton versions for Steam and Lutris", "Versiones de Proton para Steam y Lutris"),
 ("Kiwix", "org.kiwix.desktop", "studio", "Wikipedia senza internet", "Wikipedia without internet", "Wikipedia sin internet"),
 ("GCompris", "org.kde.gcompris", "studio", "Giochi educativi per bambini", "Educational games for children", "Juegos educativos para niños"),
 ("Celestia", "space.celestia.Celestia", "studio", "Viaggia nell'universo", "Travel through the universe", "Viaja por el universo"),
 ("Scratch", "edu.mit.Scratch", "studio", "Impara a programmare a blocchi", "Learn block programming", "Aprende a programar con bloques"),
 ("Wike", "com.github.hugolabe.Wike", "studio", "Leggi Wikipedia", "Read Wikipedia", "Lee Wikipedia"),
 ("Gramps", "org.gramps_project.Gramps", "studio", "Albero genealogico", "Family tree", "Árbol genealógico"),
 ("BleachBit", "org.bleachbit.BleachBit", "strumenti", "Libera spazio e pulisci il sistema", "Free space and clean the system", "Libera espacio y limpia el sistema"),
 ("Impression", "io.gitlab.adhami3310.Impression", "strumenti", "Crea chiavette USB avviabili", "Create bootable USB sticks", "Crea memorias USB de arranque"),
 ("Popsicle", "com.system76.Popsicle", "strumenti", "Scrivi ISO su più chiavette", "Write ISOs to several USB sticks", "Graba ISO en varias memorias USB"),
 ("Meld", "org.gnome.meld", "strumenti", "Confronta file e cartelle", "Compare files and folders", "Compara archivos y carpetas"),
 ("Cryptomator", "org.cryptomator.Cryptomator", "strumenti", "Cartelle cifrate per il cloud", "Encrypted folders for the cloud", "Carpetas cifradas para la nube"),
 ("Czkawka", "com.github.qarmin.czkawka", "strumenti", "Trova file doppi e inutili", "Find duplicate and useless files", "Encuentra archivos duplicados e inútiles"),
 ("Geany", "org.geany.Geany", "strumenti", "Editor di codice leggero", "Light code editor", "Editor de código ligero"),
 ("Editor di testo", "org.gnome.TextEditor", "strumenti", "Editor di testo semplice", "Simple text editor", "Editor de texto sencillo"),
 ("Thonny", "org.thonny.Thonny", "strumenti", "Python per chi comincia", "Python for beginners", "Python para principiantes"),
 ("Arduino IDE", "cc.arduino.IDE2", "strumenti", "Programma le schede Arduino", "Program Arduino boards", "Programa placas Arduino"),
 ("DBeaver", "io.dbeaver.DBeaverCommunity", "strumenti", "Gestione di database", "Database manager", "Gestor de bases de datos"),
 ("Boxes", "org.gnome.Boxes", "strumenti", "Macchine virtuali semplici", "Simple virtual machines", "Máquinas virtuales sencillas"),
]
buone = []
for a in NUOVE:
    i = a[1]
    out = os.path.join(c, i + ".png")
    if not os.path.exists(out):
        img = None
        for sz in ("128x128", "64x64"):
            try:
                d = urllib.request.urlopen("https://dl.flathub.org/repo/appstream/x86_64/icons/%s/%s.png" % (sz, i), timeout=25).read()
                img = Image.open(io.BytesIO(d)).convert("RGBA"); break
            except Exception:
                pass
        if img is None:
            print("  non trovato su Flathub (scartato):", i); continue
        img.resize((40, 40), Image.LANCZOS).save(out)
    buone.append(a)
print("programmi con icona: %d su %d" % (len(buone), len(NUOVE)))
if not buone:
    print("ERRORE: nessuna icona scaricata (internet?)"); sys.exit(1)

def q(s): return json.dumps(s, ensure_ascii=False)
for R in ("/mnt/lfs", "/root/magi-overlay"):
    p = R + "/usr/bin/maginat-negozio"
    righe = open(p, encoding="utf-8").read().split("\n")
    ini = next(k for k, r in enumerate(righe) if r.startswith("APPS = ["))
    fine = next(k for k in range(ini, len(righe)) if righe[k] == "]")
    agg = 0
    for a in buone:
        if any(('"%s"' % a[1]) in r for r in righe[ini:fine]):
            continue
        ult = max(k for k in range(ini + 1, fine) if ('"%s",' % a[2]) in righe[k][:60 + len(a[2])] or ('", "%s", "' % a[2]) in righe[k])
        righe.insert(ult + 1, "    (%s)," % ", ".join(q(x) for x in a))
        fine += 1; agg += 1
    tmp = "/root/negozio-prova.py"
    open(tmp, "w", encoding="utf-8").write("\n".join(righe))
    py_compile.compile(tmp, doraise=True)
    shutil.copy(tmp, p); os.chmod(p, 0o755)
    print("%s: aggiunti %d programmi" % (R, agg))
os.remove("/root/negozio-prova.py")
PY
for R in /mnt/lfs /root/magi-overlay; do
  mkdir -p $R/usr/share/maginat/store-icons
  cp -p "$C"/*.png $R/usr/share/maginat/store-icons/
  chmod 644 $R/usr/share/maginat/store-icons/*.png
  echo "$R: $(ls $R/usr/share/maginat/store-icons | wc -l) icone; programmi nel Negozio: $(grep -c '^    ("' $R/usr/bin/maginat-negozio)"
done
echo NEGOZIO-APP-OK
