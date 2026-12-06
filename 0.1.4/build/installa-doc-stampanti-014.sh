#!/bin/bash
# Maginat 0.1.4 - aggiunge il driver Epson (epson-inkjet-printer-escpr 1.7.17) a SOURCE-CODE.txt e all'elenco licenze nell'immagine e nell'overlay. Da root, FUORI dalla chroot. Rilanciabile.
set -e
[ "$(id -u)" = 0 ] || { echo "Serve root"; exit 1; }
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
OVL=/root/magi-overlay
BK=/root/backup-doc-stampanti-014
python3 - "$BK" "$OVL" <<'PY'
import sys, os, glob, shutil
bk, ovl = sys.argv[1:3]
SRC_REP = [
 ("older than Broadwell). Their sources are in maginat-0.1.4-sources.tar.",
  "older than Broadwell) and the printer drivers: Epson (epson-inkjet-printer-escpr 1.7.17), foo2zjs 20200505 (HP LaserJet 1018/1020/P1102 and others) and the Foomatic printer database 20230202 (all free software, GPL-2.0-or-later or compatible). Their sources are in maginat-0.1.4-sources.tar."),
 ("precedenti a Broadwell). I loro sorgenti sono in maginat-0.1.4-sources.tar.",
  "precedenti a Broadwell) e i driver di stampa: Epson (epson-inkjet-printer-escpr 1.7.17), foo2zjs 20200505 (HP LaserJet 1018/1020/P1102 e altre) e il database stampanti Foomatic 20230202 (tutto software libero, GPL-2.0-or-later o compatibile). I loro sorgenti sono in maginat-0.1.4-sources.tar."),
 ("anteriores a Broadwell). Sus fuentes están en\nmaginat-0.1.4-sources.tar.",
  "anteriores a Broadwell) y los controladores de impresión: Epson (epson-inkjet-printer-escpr 1.7.17), foo2zjs 20200505 (HP LaserJet 1018/1020/P1102 y otras) y la base de datos de impresoras Foomatic 20230202 (todo software libre, GPL-2.0-or-later o compatible). Sus fuentes están en\nmaginat-0.1.4-sources.tar."),
]
LIC = "epson-inkjet-printer-escpr-1.7.17: GPL-2.0-or-later (driver di stampa Epson ESC/P-R per le serie L, ET, XP, WF e altre; senza librerie chiuse)\nfoo2zjs-20200505: GPL-2.0-or-later (driver HP LaserJet 1018/1020/P1102, Dell, Konica Minolta, Kyocera...; firmware NON incluso)\nfoomatic-db-20230202: licenze libere miste GPL/MIT (circa 4300 PPD compressi, vedi /usr/share/licenses/foomatic-db-compressed-ppds)\n"
def salva(p, base):
    d = os.path.join(bk, base, os.path.relpath(p, base if base != "/mnt/lfs" else "/mnt/lfs"))
    if not os.path.exists(d):
        os.makedirs(os.path.dirname(d), exist_ok=True); shutil.copy2(p, d)
n = 0
for base in ("/mnt/lfs", ovl):
    tag = "img" if base == "/mnt/lfs" else "ovl"
    for p in glob.glob(base + "/usr/share/maginat/SOURCE-CODE.txt"):
        s = open(p, encoding="utf-8").read()
        if "epson-inkjet-printer-escpr" in s:
            print("gia' fatto:", p); continue
        for a, b in SRC_REP:
            if a not in s: sys.exit("ERRORE: testo non trovato in %s: %r" % (p, a[:50]))
            s = s.replace(a, b, 1)
        d = os.path.join(bk, tag, "SOURCE-CODE.txt")
        os.makedirs(bk + "/" + tag, exist_ok=True)
        if not os.path.exists(d): shutil.copy2(p, d)
        open(p, "w", encoding="utf-8").write(s); print("aggiornato:", p); n += 1
    cands = glob.glob(base + "/usr/share/licenses/LICENZE*.txt") + glob.glob(base + "/usr/share/maginat/LICENZE*.txt") + glob.glob(base + "/usr/share/licenses/MAGINAT-LICENZE*.txt")
    for p in cands:
        L = open(p, encoding="utf-8").read().split("\n")
        if any("epson-inkjet-printer-escpr" in x for x in L):
            print("gia' fatto:", p); continue
        i = next((k for k, x in enumerate(L) if x.startswith("elogind-")), None)
        if i is None: print("saltato (elogind non trovato):", p); continue
        os.makedirs(bk + "/" + tag, exist_ok=True)
        d = os.path.join(bk, tag, os.path.basename(p))
        if not os.path.exists(d): shutil.copy2(p, d)
        L.insert(i + 1, LIC.rstrip("\n"))
        open(p, "w", encoding="utf-8").write("\n".join(L)); print("aggiornato:", p); n += 1
print("file aggiornati:", n)
PY
find /mnt/lfs/usr -maxdepth 3 -name 'LICENZE*' 2>/dev/null | head
echo FATTO-DOC-STAMPANTI
