#!/bin/bash
# Maginat 0.1.4 - aggiunge foo2zjs e Foomatic a SOURCE-CODE.txt e alle licenze (immagine + overlay). Da root, FUORI dalla chroot. Rilanciabile.
set -e
[ "$(id -u)" = 0 ] || { echo "Serve root"; exit 1; }
mountpoint -q /mnt/lfs || mount -o loop /root/lfs.img /mnt/lfs
python3 - /root/backup-doc-driver-extra-014 /root/magi-overlay <<'PY'
import sys, os, shutil
bk, ovl = sys.argv[1:3]
REP = [
 ("and the Epson printer drivers (epson-inkjet-printer-escpr 1.7.17, GPL-2.0-or-later). Their",
  "and the printer drivers: Epson (epson-inkjet-printer-escpr 1.7.17), foo2zjs 20200505 (HP LaserJet 1018/1020/P1102 and others) and the Foomatic printer database 20230202 (all free software, GPL-2.0-or-later or compatible). Their"),
 ("e i driver di stampa Epson (epson-inkjet-printer-escpr 1.7.17, GPL-2.0-or-later). I loro",
  "e i driver di stampa: Epson (epson-inkjet-printer-escpr 1.7.17), foo2zjs 20200505 (HP LaserJet 1018/1020/P1102 e altre) e il database stampanti Foomatic 20230202 (tutto software libero, GPL-2.0-or-later o compatibile). I loro"),
 ("y los controladores de impresión Epson (epson-inkjet-printer-escpr 1.7.17, GPL-2.0-or-later). Sus",
  "y los controladores de impresión: Epson (epson-inkjet-printer-escpr 1.7.17), foo2zjs 20200505 (HP LaserJet 1018/1020/P1102 y otras) y la base de datos de impresoras Foomatic 20230202 (todo software libre, GPL-2.0-or-later o compatible). Sus"),
]
LIC = ["foo2zjs-20200505: GPL-2.0-or-later (driver HP LaserJet 1018/1020/P1102, Dell, Konica Minolta, Kyocera...; firmware NON incluso)",
       "foomatic-db-20230202: licenze libere miste GPL/MIT (circa 4300 PPD compressi, vedi /usr/share/licenses/foomatic-db-compressed-ppds)"]
def salva(p, tag):
    d = os.path.join(bk, tag, os.path.basename(p)); os.makedirs(os.path.dirname(d), exist_ok=True)
    if not os.path.exists(d): shutil.copy2(p, d)
for base, tag in (("/mnt/lfs", "img"), (ovl, "ovl")):
    p = base + "/usr/share/maginat/SOURCE-CODE.txt"
    s = open(p, encoding="utf-8").read()
    if "foo2zjs" in s: print("gia' fatto:", p)
    else:
        for a, b in REP:
            if a not in s: sys.exit("ERRORE: testo non trovato in %s: %r" % (p, a[:50]))
            s = s.replace(a, b, 1)
        salva(p, tag); open(p, "w", encoding="utf-8").write(s); print("aggiornato:", p)
    p = base + "/usr/share/licenses/LICENZE.txt"
    L = open(p, encoding="utf-8").read().split("\n")
    if any("foo2zjs" in x for x in L): print("gia' fatto:", p)
    else:
        i = next((k for k, x in enumerate(L) if x.startswith("epson-inkjet-printer-escpr")), None)
        if i is None: sys.exit("ERRORE: riga Epson non trovata in " + p)
        salva(p, tag); L[i+1:i+1] = LIC; open(p, "w", encoding="utf-8").write("\n".join(L)); print("aggiornato:", p)
PY
grep -c foo2zjs /mnt/lfs/usr/share/maginat/SOURCE-CODE.txt /mnt/lfs/usr/share/licenses/LICENZE.txt
echo FATTO-DOC-DRIVER-EXTRA
