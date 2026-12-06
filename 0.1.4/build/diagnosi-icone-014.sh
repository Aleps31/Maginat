#!/bin/bash
# Maginat 0.1.4 - DIAGNOSI icone generiche (non modifica nulla). Da ROOT. Scrive il report in lavoro/icone-report.txt
python3 - <<'PY'
import os, re, glob
R = "/mnt/lfs"
ICONS = R + "/usr/share/icons"
PIX = R + "/usr/share/pixmaps"
OUT = "/home/alessandropisanu/Scaricati/Maginat/v0.1.4/lavoro/icone-report.txt"
exts = (".png", ".svg", ".xpm", ".svgz")
idx = {}
for root, d, fs in os.walk(ICONS):
    th = os.path.relpath(root, ICONS).split(os.sep)[0]
    for f in fs:
        if f.endswith(exts):
            idx.setdefault(os.path.splitext(f)[0], set()).add(th)
for f in os.listdir(PIX) if os.path.isdir(PIX) else []:
    if f.endswith(exts): idx.setdefault(os.path.splitext(f)[0], set()).add("pixmaps")
out = []
# 1) applicazioni nel menu
out.append("== APPLICAZIONI nel menu: icona mancante o solo generica")
GEN = {"application-x-executable", "applications-other", "application-default-icon", "image-missing", "gtk-missing-image"}
n = 0
for p in sorted(glob.glob(R + "/usr/share/applications/*.desktop")):
    try:
        t = open(p, errors="ignore").read()
    except OSError:                      # collegamento assoluto verso /opt/... dentro l'immagine
        try:
            tg = os.readlink(p)
            t = open((R + tg) if tg.startswith("/") else os.path.join(os.path.dirname(p), tg), errors="ignore").read()
        except OSError:
            out.append("  COLLEG. ROTTO %s" % os.path.basename(p)); n += 1; continue
    sec = t.split("[Desktop Entry]", 1)[-1].split("\n[", 1)[0]
    if re.search(r"^(NoDisplay|Hidden)=true", sec, re.M): continue
    m = re.search(r"^Icon=(.*)$", sec, re.M)
    nm = re.search(r"^Name=(.*)$", sec, re.M)
    name = nm.group(1) if nm else "?"
    ic = m.group(1).strip() if m else ""
    base = os.path.basename(p)
    if not ic: out.append("  SENZA Icon=   %-40s %s" % (base, name)); n += 1; continue
    if ic.startswith("/"):
        if not os.path.exists(R + ic): out.append("  FILE ASSENTE  %-40s %s -> %s" % (base, name, ic)); n += 1
        continue
    if ic in GEN or ic not in idx:
        out.append("  MANCA         %-40s %s -> %s" % (base, name, ic)); n += 1
out.append("  totale: %d" % n)
# 2) tipi di file piu comuni: l'icona specifica esiste?
out.append("")
out.append("== TIPI DI FILE: manca l'icona specifica (usera quella generica)")
globs = R + "/usr/share/mime/globs2"
tipi = []
if os.path.exists(globs):
    for l in open(globs):
        if l.startswith("#") or ":" not in l: continue
        pr, mt, pat = l.rstrip("\n").split(":")[:3]
        if pat.startswith("*.") and "[" not in pat: tipi.append((mt, pat))
visti = set(); mancanti = []
for mt, pat in tipi:
    if mt in visti: continue
    visti.add(mt)
    nm = mt.replace("/", "-")
    if nm not in idx: mancanti.append((mt, pat))
POP = ("pdf","msword","officedocument","opendocument","zip","x-tar","gzip","bzip","x-xz","7z","rar","x-iso","x-cd-image","audio/","video/","image/","text/","html","json","xml","x-shellscript","x-python","javascript","x-sql","epub","x-desktop","font","x-executable","x-appimage","x-deb","x-rpm","x-bittorrent","markdown","csv","x-ms-dos","x-sharedlib","octet-stream","postscript","rtf","x-ruby","x-php","x-java","x-c","x-csrc","x-chdr","x-c++","x-makefile","x-yaml","toml","x-log","x-subrip","x-ssh","x-pem","pgp","calendar","vcard","x-vhd","x-qemu","x-raw-disk")
comuni = [(m, p) for m, p in mancanti if any(k in m for k in POP)]
out.append("  tipi con estensione nel database: %d, senza icona specifica: %d (di cui comuni: %d)" % (len(visti), len(mancanti), len(comuni)))
for m, p in comuni: out.append("  %-50s %s" % (m, p))
# 3) quali temi hanno cosa
out.append("")
out.append("== TEMI presenti: " + ", ".join(sorted(d for d in os.listdir(ICONS) if os.path.isdir(os.path.join(ICONS, d)))))
open(OUT, "w").write("\n".join(out) + "\n")
print("\n".join(out[:60]))
print("... report completo:", OUT)
PY
chown alessandropisanu:alessandropisanu /home/alessandropisanu/Scaricati/Maginat/v0.1.4/lavoro/icone-report.txt 2>/dev/null
