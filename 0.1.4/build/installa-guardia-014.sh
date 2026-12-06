#!/bin/bash
# Maginat 0.1.4 - correzioni da prova Dell:
#  1) Maginat USB: in live non elenca piu' la chiavetta da cui e' partito il sistema (legge /etc/maginat-bootdev)
#  2) Installer (testo e grafico): stessa esclusione della chiavetta di avvio dall'elenco dei dischi (solo se la riga e' quella attesa)
#  3) Comandi Maginat: "magi info NOME" tradotto (NAME / NOMBRE)
# Da ROOT, fuori dalla chroot. Rilanciabile. Backup in /root/backup-guardia-014. Ripristino: bash installa-guardia-014.sh ripristina
set -u
[ "$(id -u)" -eq 0 ] || { echo "ERRORE: lancialo come root"; exit 1; }
[ -d /sources ] && { echo "ERRORE: sei dentro la chroot"; exit 1; }
LFS=/mnt/lfs; OV=/root/magi-overlay; BK=/root/backup-guardia-014
mountpoint -q "$LFS" || mount -o loop /root/lfs.img "$LFS"
[ -d "$OV" ] || { echo "ERRORE: manca $OV"; exit 1; }
FILES="usr/bin/maginat-usb usr/bin/maginat-comandi"
for r in usr/bin usr/sbin; do for f in maginat-installa maginat-installa-grafico; do [ -f "$LFS/$r/$f" ] && FILES="$FILES $r/$f"; done; done
if [ "${1:-}" = ripristina ]; then
  [ -d "$BK" ] || { echo "Niente da ripristinare (manca $BK)"; exit 1; }
  for R in "$LFS" "$OV"; do n=$(basename "$R"); for f in $FILES; do [ -e "$BK/$n-$(echo $f | tr / _)" ] && cp -a "$BK/$n-$(echo $f | tr / _)" "$R/$f"; done; done
  echo RIPRISTINATO; exit 0
fi
mkdir -p "$BK"
for R in "$LFS" "$OV"; do n=$(basename "$R"); for f in $FILES; do
  [ -f "$R/$f" ] && { [ -e "$BK/$n-$(echo $f | tr / _)" ] || cp -a "$R/$f" "$BK/$n-$(echo $f | tr / _)"; }
done; done
cat > /tmp/guardia-patch.py <<'PY'
import sys, re
p, tipo = sys.argv[1], sys.argv[2]
s = open(p, encoding="utf-8").read()
def uno(a):
    if s.count(a) != 1: sys.exit("ANCORA-NON-TROVATA: %s in %s" % (a[:50], p))
if tipo == "usb":
    if "maginat-bootdev" in s: print("  gia' a posto:", p); sys.exit(0)
    a1 = "def dischi():"; a2 = '        real = os.path.realpath(d["path"])\n'
    uno(a1); uno(a2)
    fn = '''def disco_avvio():
    """Disco da cui e' partita la live (scritto dall'initramfs in /etc/maginat-bootdev); vuoto se non e' una live."""
    try:
        b = open("/etc/maginat-bootdev").read().strip()
    except OSError:
        return ""
    if not b.startswith("/dev/"):
        return ""
    try:
        pk = subprocess.run(["lsblk", "-no", "PKNAME", b], capture_output=True, text=True, timeout=10).stdout.split()
        return os.path.realpath("/dev/" + pk[0]) if pk else os.path.realpath(b)
    except Exception:
        return os.path.realpath(b)


'''
    s = s.replace(a1, fn + a1)
    s = s.replace(a2, a2 + '        if disco_avvio() and real == disco_avvio():\n            continue\n')
elif tipo == "comandi":
    if 't("NOME", "NAME", "NOMBRE")' in s: print("  gia' a posto:", p); sys.exit(0)
    uno('("magi info", "NOME",')
    s = s.replace('("magi info", "NOME",', '("magi info", t("NOME", "NAME", "NOMBRE"),')
elif tipo == "installa":
    if "BOOTD=$(lsblk" in s: print("  gia' a posto:", p); sys.exit(0)
    m = re.findall(r'^(.*)(lsblk -dno NAME,SIZE,(?:TRAN,)?MODEL -e 7,11)(.*)$', s, flags=re.M)
    if len(m) != 1: sys.exit("ANCORA-NON-TROVATA: elenco dischi in %s (%d righe)" % (p, len(m)))
    pre = 'BOOTD=$(lsblk -no PKNAME "$(cat /etc/maginat-bootdev 2>/dev/null)" 2>/dev/null | head -1); [ -n "$BOOTD" ] || BOOTD=$(basename "$(cat /etc/maginat-bootdev 2>/dev/null)" 2>/dev/null)  # maginat-bootdev\n'
    s = re.sub(r'^(.*)(lsblk -dno NAME,SIZE,(?:TRAN,)?MODEL -e 7,11)(.*)$',
               lambda mo: pre + mo.group(1) + mo.group(2) + ' | grep -v "^${BOOTD:-@@@} "' + mo.group(3), s, count=1, flags=re.M)
open(p, "w", encoding="utf-8").write(s)
print("  patch ok:", p)
PY
ko=0
for R in "$LFS" "$OV"; do
  echo "== $(basename "$R")"
  for f in $FILES; do
    [ -f "$R/$f" ] || { echo "  (assente in $(basename "$R"): $f)"; continue; }
    case "$f" in
      */maginat-usb) t=usb ;; */maginat-comandi) t=comandi ;; *) t=installa ;;
    esac
    cp -a "$R/$f" "/tmp/guardia-prova"
    if python3 /tmp/guardia-patch.py /tmp/guardia-prova "$t" >/tmp/guardia-esito 2>&1; then
      case "$t" in
        usb|comandi) python3 -m py_compile /tmp/guardia-prova 2>/dev/null || { echo "  ERRORE: $f non compila dopo la patch, non lo tocco"; ko=1; continue; } ;;
        *) bash -n /tmp/guardia-prova 2>/dev/null || { echo "  ERRORE: $f non e' piu' uno script valido, non lo tocco"; ko=1; continue; } ;;
      esac
      python3 /tmp/guardia-patch.py "$R/$f" "$t"
    else
      echo "  SALTATO $f: $(cat /tmp/guardia-esito)"; [ "$t" = installa ] || ko=1
    fi
  done
done
rm -f /tmp/guardia-prova /tmp/guardia-esito /tmp/guardia-patch.py
echo "== controllo"
grep -c 'maginat-bootdev' "$LFS/usr/bin/maginat-usb" "$OV/usr/bin/maginat-usb"
for r in usr/bin usr/sbin; do for f in maginat-installa maginat-installa-grafico; do [ -f "$LFS/$r/$f" ] && grep -c 'BOOTD=\$(lsblk' "$LFS/$r/$f"; done; done
[ $ko -eq 0 ] && echo FATTO-GUARDIA || echo "FATTO-GUARDIA con avvisi (guarda sopra)"
