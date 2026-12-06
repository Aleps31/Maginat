import itertools
import math
import os
import shutil
import subprocess
import time
import tkinter as tk

IT = os.environ.get("LANG", "").startswith("it")
ES = os.environ.get("LANG", "").startswith("es")
FONT = "DejaVu Sans"
SEMI = ["♠", "♥", "♦", "♣"]
ETI = {11: "J", 12: "Q", 13: "K", 14: "A"}
SUIT_L = {"♠": "s", "♥": "h", "♦": "d", "♣": "c"}
SCALES = [0.75, 1.0, 1.25, 1.5, 2.0]
ASSET_DIR = os.environ.get("MAGINAT_GIOCHI_ASSETS", "/usr/share/maginat/giochi")
ASSET_OK = os.path.isdir(ASSET_DIR)
CONF = os.path.join(os.environ.get("XDG_CONFIG_HOME") or os.path.join(os.path.expanduser("~"), ".config"), "maginat", "giochi.conf")
TEMI = {
    "maginat": dict(ui="#0d1626", panel="#0a1424", accent="#f08a3c", testo="#e6edf7", linea="#f08a3c", cerchio="#3b5f94", outer="#0a0f18",
                    off="#162236", pri=("#f08a3c", "#f6a05c"), alt=("#223652", "#2e4a70"), peri=("#8a2f25", "#b04032"), pri_fg="#141820",
                    dis_fg="#6c7f99", sel="#223652"),
    "verde": dict(ui="#0a3f28", panel="#06281a", accent="#ffd54a", testo="#e8f5ec", linea="#c9a227", cerchio="#2d7a4d", outer="#1a0d05",
                  off="#0f3d24", pri=("#1f8a4c", "#2fae65"), alt=("#14532d", "#1f7a45"), peri=("#8a2f25", "#b04032"), pri_fg="#ffffff",
                  dis_fg="#6f8f7d", sel="#14532d"),
}


def _leggi_tema():
    try:
        for r in open(CONF):
            if r.startswith("tavolo="):
                v = r.split("=", 1)[1].strip()
                if v in TEMI:
                    return v
    except Exception:
        pass
    return "maginat"


def _leggi_suoni():
    try:
        for r in open(CONF):
            if r.startswith("suoni="):
                return r.split("=", 1)[1].strip() != "off"
    except Exception:
        pass
    return True


SUONI = _leggi_suoni()
_PLAYER = next(([p] + a for p, a in (("paplay", []), ("pw-play", []), ("aplay", ["-q"])) if shutil.which(p)), None)


def suona(nome, ritardo=0.0):
    """Riproduce un suono breve (WAV) senza bloccare il gioco; silenzio se manca il lettore o i suoni sono spenti."""
    if not SUONI or not _PLAYER:
        return
    f = os.path.join(ASSET_DIR, "suoni", nome + ".wav")
    if not os.path.isfile(f):
        return

    def via():
        try:
            subprocess.Popen(_PLAYER + [f], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        except Exception:
            pass
    root = _SUONA_ROOT[0]
    if ritardo > 0.02 and root is not None:
        root.after(int(ritardo * 1000), via)
    else:
        via()


_SUONA_ROOT = [None]


TEMA = _leggi_tema()
PAL = TEMI[TEMA]
BASE = PAL["ui"]


def _a(col):
    """Mappa i colori storici (tema verde) sul tema attivo."""
    if col == "#ffd54a":
        return PAL["accent"]
    if col == "#e8f5ec":
        return PAL["testo"]
    if col == "#2d7a4d":
        return PAL["cerchio"]
    if col == "#9bbcab":
        return PAL["dis_fg"]
    return col


_foto = {}


def _carica(nome):
    if nome in _foto:
        return _foto[nome]
    im = None
    try:
        im = tk.PhotoImage(file=os.path.join(ASSET_DIR, nome + ".png"))
    except Exception:
        im = None
    _foto[nome] = im
    return im


FICHE_COL = {5: "#c0392b", 10: "#2471a3", 25: "#1e8449", 50: "#7d3c98", 100: "#222222", 500: "#b7950b"}
TAGLI = [500, 100, 50, 25, 10, 5]


def t(it, en, es=None):
    return it if IT else (es if (ES and es) else en)


def _rgb(h):
    return int(h[1:3], 16), int(h[3:5], 16), int(h[5:7], 16)


def mix(a, b, f):
    x, y = _rgb(a), _rgb(b)
    return "#%02x%02x%02x" % tuple(int(x[i] + (y[i] - x[i]) * f) for i in range(3))


def rr(c, x1, y1, x2, y2, r=10, **kw):
    p = [x1 + r, y1, x1 + r, y1, x2 - r, y1, x2 - r, y1, x2, y1, x2, y1 + r, x2, y1 + r, x2, y2 - r, x2, y2 - r,
         x2, y2, x2 - r, y2, x2 - r, y2, x1 + r, y2, x1 + r, y2, x1, y2, x1, y2 - r, x1, y2 - r, x1, y1 + r,
         x1, y1 + r, x1, y1]
    return c.create_polygon(p, smooth=True, **kw)


def tavolo(c, w, h):
    if hasattr(c, "sfondo"):
        c.sfondo()
        return
    base, luce = "#0a3f28", "#1b8052"
    c.create_rectangle(0, 0, w, h, fill=base, outline="")
    n = 26
    for i in range(n):
        f = i / (n - 1)
        rx = w * 0.66 * (1 - f * 0.88)
        ry = h * 0.62 * (1 - f * 0.88)
        c.create_oval(w / 2 - rx, h / 2 - ry, w / 2 + rx, h / 2 + ry, fill=mix(base, luce, f), outline="")


def targa(c, x, y, testo, fill="#e8f5ec", anchor="nw", size=13, bold=True):
    fill = _a(fill)
    try:
        import tkinter.font as tkf
        w = tkf.Font(root=c.c, family=FONT, size=size, weight="bold" if bold else "normal").measure(testo) + 22
    except Exception:
        w = len(testo) * size * 0.78 + 20
    h = size * 2.0
    x1 = x if anchor in ("nw", "w", "sw") else (x - w if anchor in ("ne", "e", "se") else x - w / 2)
    y1 = y if anchor in ("nw", "n", "ne") else (y - h if anchor in ("sw", "s", "se") else y - h / 2)
    rr(c, x1 + 1.5, y1 + 3, x1 + w + 1.5, y1 + h + 3, 8, fill=mix(PAL["outer"], PAL["panel"], .35), outline="")
    rr(c, x1, y1, x1 + w, y1 + h, 8, fill=PAL["panel"], outline=PAL["linea"], width=1.5)
    rr(c, x1 + 3, y1 + 3, x1 + w - 3, y1 + h * 0.46, 6, fill=mix(PAL["panel"], "#ffffff", .06), outline="")
    c.create_text(x1 + w / 2, y1 + h / 2, text=testo, fill=fill, font=(FONT, size, "bold" if bold else "normal"))


PIP = {
    2: [(1, 0), (1, 1)], 3: [(1, 0), (1, .5), (1, 1)],
    4: [(0, 0), (2, 0), (0, 1), (2, 1)], 5: [(0, 0), (2, 0), (0, 1), (2, 1), (1, .5)],
    6: [(0, 0), (2, 0), (0, .5), (2, .5), (0, 1), (2, 1)],
    7: [(0, 0), (2, 0), (0, .5), (2, .5), (0, 1), (2, 1), (1, .25)],
    8: [(0, 0), (2, 0), (0, .5), (2, .5), (0, 1), (2, 1), (1, .25), (1, .75)],
    9: [(0, 0), (2, 0), (0, 1 / 3), (2, 1 / 3), (0, 2 / 3), (2, 2 / 3), (0, 1), (2, 1), (1, .5)],
    10: [(0, 0), (2, 0), (0, 1 / 3), (2, 1 / 3), (0, 2 / 3), (2, 2 / 3), (0, 1), (2, 1), (1, 1 / 6), (1, 5 / 6)],
}


def corona(c, cx, yc, w, h, tipo):
    oro, bordo = "#e0a82e", "#8a6414"
    if tipo == 11:
        c.create_polygon(cx - .13 * w, yc + .05 * h, cx - .10 * w, yc - .03 * h, cx + .10 * w, yc - .06 * h, cx + .13 * w, yc + .05 * h,
                         fill="#2e8b57", outline="#14502e", smooth=False)
        c.create_line(cx + .08 * w, yc - .05 * h, cx + .20 * w, yc - .14 * h, fill="#c0392b", width=2)
        return
    pts = [cx - .13 * w, yc + .05 * h, cx - .13 * w, yc - .05 * h, cx - .065 * w, yc, cx, yc - .07 * h,
           cx + .065 * w, yc, cx + .13 * w, yc - .05 * h, cx + .13 * w, yc + .05 * h]
    c.create_polygon(pts, fill=oro, outline=bordo)
    if tipo == 12:
        for dx in (-.065, 0, .065):
            c.create_oval(cx + dx * w - 2, yc - .02 * h, cx + dx * w + 2, yc + .02 * h, fill="#c0392b", outline="")


def carta(c, x, y, k, w=72, h=104, coperta=False, evid=False):
    if hasattr(c, "immagine"):
        wi, hi = int(round(w)), int(round(h))
        if (wi, hi) in ((72, 104), (64, 92)) and abs(w - wi) < 0.01 and abs(h - hi) < 0.01:
            if evid:
                c.immagine("gl-%d-%s" % (wi, c.tag), x - 10, y - 10)
            nome = ("cb-%s-%s-%d" % (TEMA, c.tag, wi)) if coperta else ("c-%d%s-%s-%d" % (k[0], SUIT_L[k[1]], c.tag, wi))
            if c.immagine(nome, x - 10, y - 10):
                return
    f = w / 72.0
    rr(c, x + 5, y + 8, x + w + 5, y + h + 8, 10, fill="#073d25", outline="")
    rr(c, x + 3, y + 5, x + w + 3, y + h + 5, 9, fill="#052a1a", outline="")
    if coperta:
        rr(c, x, y, x + w, y + h, 9, fill="#fdfdf8", outline="#3a3a3a", width=2)
        rr(c, x + 5, y + 5, x + w - 5, y + h - 5, 6, fill="#1d3c6e", outline="#1d3c6e")
        x0, x1, y0, y1 = x + 5, x + w - 5, y + 5, y + h - 5
        pas = 14 * f
        b = y0 - x1
        while b <= y1 - x0:
            a1, a2 = max(x0, y0 - b), min(x1, y1 - b)
            if a1 < a2:
                c.create_line(a1, a1 + b, a2, a2 + b, fill="#2f5aa0")
            b += pas
        b = y0 + x0
        while b <= y1 + x1:
            a1, a2 = max(x0, b - y1), min(x1, b - y0)
            if a1 < a2:
                c.create_line(a1, b - a1, a2, b - a2, fill="#2f5aa0")
            b += pas
        rr(c, x + 5, y + 5, x + w - 5, y + h - 5, 6, fill="", outline="#9bbcf0", width=1)
        c.create_oval(x + w / 2 - 17 * f, y + h / 2 - 17 * f, x + w / 2 + 17 * f, y + h / 2 + 17 * f, fill="#07142a", outline="#ffffff", width=2)
        c.create_text(x + w / 2, y + h / 2, text="M", fill="#ffffff", font=(FONT, int(17 * f), "bold"))
        return
    r, s = k
    col = "#cf2e22" if s in "♥♦" else "#161616"
    if evid:
        rr(c, x - 4, y - 4, x + w + 4, y + h + 4, 12, fill="#ffd54a", outline="")
    rr(c, x, y, x + w, y + h, 9, fill="#fdfdf8", outline="#ffd54a" if evid else "#3a3a3a", width=3 if evid else 2)
    c.create_line(x + 10 * f, y + 3, x + w - 10 * f, y + 3, fill="#ffffff", width=1)
    c.create_line(x + 10 * f, y + h - 3, x + w - 10 * f, y + h - 3, fill="#e6e4d6", width=1)
    e = ETI.get(r, str(r))
    c.create_text(x + 7 * f, y + 4 * f, text=e, fill=col, anchor="nw", font=(FONT, int(13 * f), "bold"))
    c.create_text(x + 8 * f, y + 21 * f, text=s, fill=col, anchor="nw", font=(FONT, int(11 * f)))
    c.create_text(x + w - 7 * f, y + h - 4 * f, text=e, fill=col, anchor="se", font=(FONT, int(13 * f), "bold"), angle=0)
    c.create_text(x + w - 8 * f, y + h - 21 * f, text=s, fill=col, anchor="se", font=(FONT, int(11 * f)))
    cx = x + w / 2
    if r in PIP:
        x0, x1 = x + w * 0.38, x + w * 0.62
        y0, y1 = y + h * 0.25, y + h * 0.75
        for ci, rf in PIP[r]:
            px = x0 + (x1 - x0) * ci / 2.0
            py = y0 + (y1 - y0) * rf
            c.create_text(px, py, text=s, fill=col, font=(FONT, max(7, int(12 * f))), angle=180 if rf > 0.5 else 0)
    elif r == 14:
        c.create_text(cx, y + h / 2 + 2 * f, text=s, fill=col, font=(FONT, int(38 * f)))
    else:
        rr(c, x + 15 * f, y + 17 * f, x + w - 15 * f, y + h - 17 * f, 6, fill="#f6efd8", outline=col, width=1)
        rr(c, x + 19 * f, y + 21 * f, x + w - 19 * f, y + h - 21 * f, 4, fill="", outline="#c9a227", width=1)
        corona(c, cx, y + h * 0.31, w, h, r)
        c.create_text(cx, y + h * 0.51, text=e, fill=col, font=(FONT, int(24 * f), "bold"))
        c.create_text(cx, y + h * 0.71, text=s, fill=col, font=(FONT, int(17 * f)))


def fiche(c, x, y, v, r=20):
    if hasattr(c, "immagine") and c.immagine("ch-%d-%d-%s" % (v, int(r), c.tag), x - r - 10, y - r - 10):
        return
    col = FICHE_COL.get(v, "#555555")
    c.create_oval(x - r + 2, y - r + 4, x + r + 2, y + r + 4, fill="#052a1a", outline="")
    c.create_oval(x - r, y - r, x + r, y + r, fill=mix(col, "#000000", 0.25), outline="#1a1a1a", width=1)
    for i in range(8):
        c.create_arc(x - r, y - r, x + r, y + r, start=i * 45 - 11, extent=22, style="pieslice", fill="#fdfdf8", outline="")
    c.create_oval(x - r * 0.80, y - r * 0.80, x + r * 0.80, y + r * 0.80, fill=col, outline="#fdfdf8", width=1)
    c.create_oval(x - r * 0.58, y - r * 0.58, x + r * 0.58, y + r * 0.58, fill=mix(col, "#ffffff", 0.16), outline=mix(col, "#000000", 0.3))
    c.create_arc(x - r * 0.9, y - r * 0.9, x + r * 0.9, y + r * 0.9, start=95, extent=60, style="arc", outline=mix(col, "#ffffff", 0.55), width=2)
    c.create_text(x, y, text=str(v), fill="#ffffff" if v != 500 else "#000000", font=(FONT, max(7, int(r * 0.48)), "bold"))


def dealer(c, cx, cy, s=1.0, umore="neutro"):
    if hasattr(c, "immagine") and c.immagine("dl-%s-%d-%s" % (umore, int(round(s * 100)), c.tag), cx - 110, cy - 70):
        return
    pelle, ombra = "#e9c29c", "#b88a60"
    k = lambda v: v * s
    c.create_polygon(cx - k(64), cy + k(78), cx - k(60), cy + k(42), cx - k(34), cy + k(29), cx + k(34), cy + k(29),
                     cx + k(60), cy + k(42), cx + k(64), cy + k(78), smooth=True, fill="#1a1b24", outline="#05060a", width=2)
    c.create_rectangle(cx - k(9), cy + k(18), cx + k(9), cy + k(34), fill=ombra, outline="")
    c.create_polygon(cx - k(17), cy + k(29), cx + k(17), cy + k(29), cx, cy + k(66), fill="#f6f6f2", outline="#c8c8c0")
    c.create_line(cx - k(34), cy + k(32), cx - k(8), cy + k(70), fill="#3a3c4c", width=max(1, k(2)))
    c.create_line(cx + k(34), cy + k(32), cx + k(8), cy + k(70), fill="#3a3c4c", width=max(1, k(2)))
    c.create_polygon(cx, cy + k(33), cx - k(15), cy + k(25), cx - k(15), cy + k(41), fill="#b8201a", outline="#6e0e0a")
    c.create_polygon(cx, cy + k(33), cx + k(15), cy + k(25), cx + k(15), cy + k(41), fill="#b8201a", outline="#6e0e0a")
    c.create_oval(cx - k(4), cy + k(29), cx + k(4), cy + k(37), fill="#d92b24", outline="#6e0e0a")
    c.create_oval(cx - k(46), cy + k(46), cx - k(30), cy + k(62), fill="#07142a", outline="#ffffff", width=1)
    c.create_text(cx - k(38), cy + k(54), text="M", fill="#ffffff", font=(FONT, max(6, int(8 * s)), "bold"))
    c.create_oval(cx - k(27), cy - k(6), cx - k(21), cy + k(8), fill=pelle, outline=ombra)
    c.create_oval(cx + k(21), cy - k(6), cx + k(27), cy + k(8), fill=pelle, outline=ombra)
    c.create_oval(cx - k(24), cy - k(32), cx + k(24), cy + k(26), fill=pelle, outline=ombra, width=1)
    c.create_arc(cx - k(25), cy - k(34), cx + k(25), cy + k(22), start=25, extent=130, style="chord", fill="#2a1d14", outline="#2a1d14")
    c.create_polygon(cx - k(26), cy - k(19), cx + k(26), cy - k(19), cx + k(36), cy - k(9), cx - k(36), cy - k(9),
                     fill="#2fb36c", outline="#14683a", width=1)
    c.create_line(cx - k(25), cy - k(20), cx + k(25), cy - k(20), fill="#8fe3b4", width=1)
    for dx in (-9, 9):
        c.create_line(cx + k(dx) - k(5), cy - k(4), cx + k(dx) + k(5), cy - k(4), fill="#2a1d14", width=max(1, k(1.5)))
        c.create_oval(cx + k(dx) - k(4), cy, cx + k(dx) + k(4), cy + k(7), fill="#ffffff", outline="#555555")
        c.create_oval(cx + k(dx) - k(2), cy + k(2), cx + k(dx) + k(2), cy + k(6), fill="#1a1a1a", outline="")
    c.create_line(cx, cy + k(6), cx - k(2), cy + k(12), cx + k(1), cy + k(13), fill=ombra, width=max(1, k(1.3)))
    if umore == "sorriso":
        c.create_arc(cx - k(10), cy + k(8), cx + k(10), cy + k(22), start=200, extent=140, style="arc", outline="#7a2a22", width=max(1, k(2)))
    elif umore == "triste":
        c.create_arc(cx - k(9), cy + k(16), cx + k(9), cy + k(28), start=20, extent=140, style="arc", outline="#7a2a22", width=max(1, k(2)))
    elif umore == "sorpresa":
        c.create_oval(cx - k(4), cy + k(15), cx + k(4), cy + k(23), fill="#5a1a14", outline="#7a2a22")
    else:
        c.create_line(cx - k(7), cy + k(18), cx + k(7), cy + k(18), fill="#7a2a22", width=max(1, k(2)))
    rr(c, cx - k(86), cy + k(64), cx + k(86), cy + k(82), 6, fill="#4a2a12", outline="#1a0d05", width=2)
    c.create_line(cx - k(80), cy + k(67), cx + k(80), cy + k(67), fill="#7a4a22", width=1)
    for dx in (-36, 36):
        c.create_oval(cx + k(dx) - k(10), cy + k(56), cx + k(dx) + k(10), cy + k(70), fill=pelle, outline=ombra)




def bottone(bt, tipo="alt"):
    bg, att = PAL.get(tipo, PAL["alt"])
    fg = PAL["pri_fg"] if tipo == "pri" else "#ffffff"
    bt._mg_tipo = tipo
    bt.configure(bg=bg, fg=fg, activebackground=att, activeforeground=fg,
                 disabledforeground=PAL["dis_fg"], relief="flat", bd=0, padx=8, pady=5, highlightthickness=1,
                 highlightbackground=mix(bg, "#000000", .35), highlightcolor=PAL["accent"], cursor="hand2",
                 font=(FONT, 9, "bold" if tipo in ("pri", "peri") else "normal"))
    if not getattr(bt, "_mg_hover", False):
        bt._mg_hover = True

        def _ent(e, b=bt):
            try:
                if str(b["state"]) == "normal":
                    b.config(bg=PAL.get(b._mg_tipo, PAL["alt"])[1], highlightbackground=PAL["accent"])
            except Exception:
                pass

        def _usc(e, b=bt):
            try:
                if str(b["state"]) == "normal":
                    b.config(bg=PAL.get(b._mg_tipo, PAL["alt"])[0], highlightbackground=mix(PAL.get(b._mg_tipo, PAL["alt"])[0], "#000000", .35))
            except Exception:
                pass
        bt.bind("<Enter>", _ent, add="+")
        bt.bind("<Leave>", _usc, add="+")


def stato_bottone(bt, tipo, on):
    bt._mg_tipo = tipo
    bg = PAL.get(tipo, PAL["alt"])[0]
    bt.config(state="normal" if on else "disabled", bg=bg if on else PAL["off"],
              highlightbackground=mix(bg, "#000000", .35) if on else PAL["off"],
              font=(FONT, 9, "bold" if tipo in ("pri", "peri") and on else "normal"))


def casella(cb):
    cb.configure(bg=PAL["ui"], fg=PAL["testo"], selectcolor=PAL["sel"], activebackground=PAL["ui"], activeforeground="#ffffff",
                 highlightthickness=0, bd=0, font=(FONT, 9))


def pannello(c, x, y, testo, size=13, maxw=700, fill="#ffd54a", prog=None):
    fill = _a(fill)
    """Targa scura con bordo oro per i messaggi, centrata in x, y."""
    try:
        import tkinter.font as tkf
        tw = tkf.Font(root=c.c, family=FONT, size=size, weight="bold").measure(testo)
    except Exception:
        tw = len(testo) * size * 1.1
    righe = max(1, int(-(-tw // maxw)))
    w = min(maxw, tw) + 36
    h = righe * size * 1.9 + 12
    for d, f in ((5, .25), (3, .5), (1.5, .8)):
        rr(c, x - w / 2 + d, y - h / 2 + d + 1, x + w / 2 + d, y + h / 2 + d + 1, 10, fill=mix(PAL["outer"], PAL["ui"], f), outline="")
    rr(c, x - w / 2, y - h / 2, x + w / 2, y + h / 2, 10, fill=PAL["panel"], outline=PAL["linea"], width=1.5)
    rr(c, x - w / 2 + 3, y - h / 2 + 3, x + w / 2 - 3, y - h / 2 + 3 + h * 0.34, 7, fill=mix(PAL["panel"], "#ffffff", .06), outline="")
    c.create_text(x, y - (3 if prog is not None else 0), text=testo, fill=fill, font=(FONT, size, "bold"), width=maxw, justify="center")
    if prog is not None:
        c.create_rectangle(x - w / 2 + 14, y + h / 2 - 7, x + w / 2 - 14, y + h / 2 - 4, fill=PAL["off"], outline="")
        c.create_rectangle(x - w / 2 + 14, y + h / 2 - 7, x - w / 2 + 14 + (w - 28) * prog, y + h / 2 - 4, fill=PAL["accent"], outline="")


def badge(c, x, y, testo, rosso=False):
    c.create_oval(x - 15, y - 14, x + 17, y + 18, fill="#052a1a", outline="")
    c.create_oval(x - 16, y - 16, x + 16, y + 16, fill="#7a1d16" if rosso else PAL["panel"], outline="#ff8a7a" if rosso else PAL["accent"], width=2)
    c.create_text(x, y, text=testo, fill="#ffffff" if rosso else PAL["accent"], font=(FONT, 14, "bold"))


def cerchio(c, x, y, r, dash=(4, 4)):
    c.create_oval(x - r, y - r, x + r, y + r, outline=PAL["cerchio"], width=2, dash=dash)


def colora(w):
    w.configure(bg=PAL["ui"])


def pila(c, cx, cy, importo, r=16):
    colonne = []
    resto = importo
    for tg in TAGLI:
        n = resto // tg
        if n:
            colonne.append((tg, min(n, 8)))
            resto -= n * tg
    if not colonne:
        return
    colonne = colonne[:5]
    wtot = (len(colonne) - 1) * (2 * r + 4)
    x = cx - wtot / 2
    for tg, n in colonne:
        for i in range(n):
            fiche(c, x, cy - i * max(3, r // 4), tg, r)
        x += 2 * r + 4


def valuta(mano):
    r = sorted((k[0] for k in mano), reverse=True)
    colore = len({k[1] for k in mano}) == 1
    uniche = sorted(set(r), reverse=True)
    scala = len(uniche) == 5 and uniche[0] - uniche[4] == 4
    if set(r) == {14, 2, 3, 4, 5}:
        scala = True
        r = [5, 4, 3, 2, 1]
    cont = {}
    for x in r:
        cont[x] = cont.get(x, 0) + 1
    gruppi = sorted(cont.items(), key=lambda kv: (kv[1], kv[0]), reverse=True)
    ordine = [k for k, v in gruppi]
    forma = [v for k, v in gruppi]
    if scala and colore:
        cat = 8
    elif forma == [4, 1]:
        cat = 7
    elif forma == [3, 2]:
        cat = 6
    elif colore:
        cat = 5
    elif scala:
        cat = 4
    elif forma == [3, 1, 1]:
        cat = 3
    elif forma == [2, 2, 1]:
        cat = 2
    elif forma == [2, 1, 1, 1]:
        cat = 1
    else:
        cat = 0
    return (cat, ordine)


def migliore(carte):
    if len(carte) <= 5:
        return valuta(carte)
    return max(valuta(c) for c in itertools.combinations(carte, 5))


class Scala:
    def __init__(self, c, W, H):
        self.c, self.W, self.H = c, W, H
        self.s, self.ox, self.oy = 1.0, 0.0, 0.0

    @property
    def tag(self):
        return str(int(round(self.s * 100)))

    def immagine(self, nome, x, y):
        im = _carica(nome)
        if im is None:
            return False
        self.c.create_image(self.ox + x * self.s, self.oy + y * self.s, image=im, anchor="nw")
        return True

    def imposta(self):
        w = max(self.c.winfo_width(), 200)
        h = max(self.c.winfo_height(), 150)
        raw = min(w / self.W, h / self.H)
        if ASSET_OK:
            cand = [x for x in SCALES if x <= raw + 1e-6]
            self.s = cand[-1] if cand else raw
        else:
            self.s = raw
        self.ox = (w - self.W * self.s) / 2
        self.oy = (h - self.H * self.s) / 2

    def inv(self, x, y):
        return (x - self.ox) / self.s, (y - self.oy) / self.s

    def _co(self, a):
        return [v * self.s + (self.ox if i % 2 == 0 else self.oy) for i, v in enumerate(a)]

    def _kw(self, kw):
        kw = dict(kw)
        s = self.s
        for k in ("fill", "outline"):
            if isinstance(kw.get(k), str):
                kw[k] = _a(kw[k])
        if "width" in kw:
            kw["width"] = max(1, kw["width"] * s) if isinstance(kw["width"], (int, float)) else kw["width"]
        if "font" in kw:
            f = list(kw["font"])
            f[1] = max(6, int(round(f[1] * s)))
            kw["font"] = tuple(f)
        if "dash" in kw:
            kw["dash"] = tuple(max(1, int(d * s)) for d in kw["dash"])
        return kw

    def _mk(self, nome, a, kw):
        if len(a) == 1 and isinstance(a[0], (list, tuple)):
            a = a[0]
        return getattr(self.c, nome)(*self._co(a), **self._kw(kw))

    def create_rectangle(self, *a, **kw):
        return self._mk("create_rectangle", a, kw)

    def create_oval(self, *a, **kw):
        return self._mk("create_oval", a, kw)

    def create_line(self, *a, **kw):
        return self._mk("create_line", a, kw)

    def create_polygon(self, *a, **kw):
        return self._mk("create_polygon", a, kw)

    def create_text(self, *a, **kw):
        return self._mk("create_text", a, kw)

    def create_arc(self, *a, **kw):
        return self._mk("create_arc", a, kw)

    def sfondo(self):
        c = self.c
        w = max(c.winfo_width(), 200)
        h = max(c.winfo_height(), 150)
        im = _carica("bg-%s-%s" % (TEMA, self.tag))
        if im is not None:
            c.create_rectangle(0, 0, w, h, fill=PAL["outer"], outline="")
            c.create_image(self.ox, self.oy, image=im, anchor="nw")
            return
        base, luce = BASE, "#1b8052"
        c.create_rectangle(0, 0, w, h, fill=base, outline="")
        n = 26
        for i in range(n):
            f = i / (n - 1)
            rx = w * 0.66 * (1 - f * 0.88)
            ry = h * 0.62 * (1 - f * 0.88)
            c.create_oval(w / 2 - rx, h / 2 - ry, w / 2 + rx, h / 2 + ry, fill=mix(base, luce, f), outline="")
        c.create_text(w / 2, h * 0.60, text="MAGINAT", fill="#12633c", font=(FONT, max(10, int(46 * self.s)), "bold"))
        t = max(8, int(10 * self.s))
        for r in ((0, 0, w, t), (0, h - t, w, h), (0, 0, t, h), (w - t, 0, w, h)):
            c.create_rectangle(*r, fill="#4a2a12", outline="")
        c.create_rectangle(1, 1, w - 1, h - 1, outline="#7a4a22", width=2)
        c.create_rectangle(t * 0.5, t * 0.5, w - t * 0.5, h - t * 0.5, outline="#5f3718", width=1)
        c.create_rectangle(t, t, w - t, h - t, outline="#1a0d05", width=2)
        rr(c, t + 5, t + 5, w - t - 5, h - t - 5, 18, fill="", outline="#c9a227", width=1)

    def delete(self, *a):
        return self.c.delete(*a)


class Anim:
    """Animazioni per i giochi: carte che volano, carte che si girano, fiches che volano."""
    DUR_VOLO = 0.26
    DUR_FLIP = 0.30

    def anim_init(self, root, ridisegna):
        self._an_root = root
        _SUONA_ROOT[0] = root
        self._an_rid = ridisegna
        self._an_pend = []
        self._an_viste = {}
        self._an_voli = {}
        self._an_flip = {}
        self._an_fiche = []
        self._an_testi = []
        self._an_job = None
        self._an_att = False

    def anim_testo(self, x, y, testo, col):
        self._an_testi.append((time.monotonic(), x, y, testo, col))
        self._an_att = True
        suona("vinto" if testo.startswith("+") else "perso" if testo.startswith("-") else "tic", 0.35)

    def anim_reset(self):
        self._an_testi = []
        self._an_viste.clear()
        self._an_voli.clear()
        self._an_flip.clear()
        self._an_fiche = []
        self._an_pend = []

    def anim_carta(self, c, key, da, x, y, k, w=72, h=104, coperta=False, evid=False, ritardo=0.0):
        ora = time.monotonic()
        if key not in self._an_viste:
            self._an_voli[key] = (ora + ritardo, da)
            suona("carta", ritardo)
            self._an_viste[key] = coperta
        fl = self._an_voli.get(key)
        if fl is not None:
            u = (ora - fl[0]) / self.DUR_VOLO
            if u >= 1:
                del self._an_voli[key]
            else:
                self._an_att = True
                if u >= 0:
                    self._an_pend.append((u, fl[1], x, y, k, w, h, coperta))
                return
        prec = self._an_viste[key]
        self._an_viste[key] = coperta
        if prec and not coperta and key not in self._an_flip:
            self._an_flip[key] = ora
            suona("giro")
        fp = self._an_flip.get(key)
        if fp is not None:
            u = (ora - fp) / self.DUR_FLIP
            if u >= 1:
                del self._an_flip[key]
            else:
                self._an_att = True
                ww = max(4, int(w * abs(1 - 2 * u)))
                if ww < 26:
                    rr(c, x + (w - ww) / 2.0, y, x + (w + ww) / 2.0, y + h, min(9, ww / 2.0),
                       fill="#1d3c6e" if u < 0.5 else "#fdfdf8", outline="#3a3a3a", width=2)
                else:
                    carta(c, x + (w - ww) / 2.0, y, k, w=ww, h=h, coperta=(u < 0.5), evid=evid)
                return
        carta(c, x, y, k, w=w, h=h, coperta=coperta, evid=evid)

    def anim_fiche(self, da, a, v, r):
        self._an_fiche.append((time.monotonic(), da, a, v, r))
        suona("fiche")
        self._an_att = True

    def anim_u(self, t0, dur):
        u = (time.monotonic() - t0) / dur
        if u < 1:
            self._an_att = True
        return max(0.0, min(1.0, u))

    def anim_fine(self, c):
        ora = time.monotonic()
        for (u, da, x, y, k, w, h, cop) in self._an_pend:
            e = 1 - (1 - u) ** 3
            xx = da[0] + (x - da[0]) * e
            yy = da[1] + (y - da[1]) * e
            alz = 16 * math.sin(math.pi * min(1.0, u))
            rr(c, xx + 4 + alz * .4, yy + 6 + alz * .9, xx + w + 4 + alz * .4, yy + h + 6 + alz * .9, 8,
               fill=mix(BASE, "#000000", .35 + .1 * (alz / 16)), outline="")
            carta(c, xx, yy - alz, k, w=w, h=h, coperta=cop)
        self._an_pend = []
        vive = []
        for f in self._an_fiche:
            u = (ora - f[0]) / 0.22
            if u < 1:
                e = 1 - (1 - u) ** 3
                fx = f[1][0] + (f[2][0] - f[1][0]) * e
                fy = f[1][1] + (f[2][1] - f[1][1]) * e
                alz = 18 * math.sin(math.pi * u)
                c.create_oval(fx - f[4] * .85, fy + f[4] * .35, fx + f[4] * .85, fy + f[4] * .95, fill=mix(BASE, "#000000", .45), outline="")
                fiche(c, fx, fy - alz, f[3], f[4])
                vive.append(f)
        self._an_fiche = vive
        if vive:
            self._an_att = True
        vivi = []
        for (t0, x, y, testo, col) in self._an_testi:
            u = (ora - t0) / 1.8
            if u < 1:
                e = 1 - (1 - min(1, u * 1.4)) ** 2
                yy = y - 44 * e
                cc = col if u < 0.6 else mix(col, BASE, (u - 0.6) / 0.4)
                ombra = mix("#052a1a", BASE, 0) if u < 0.6 else mix("#052a1a", BASE, (u - 0.6) / 0.4)
                for dx, dy in ((-2, 0), (2, 0), (0, -2), (0, 2), (2, 2)):
                    c.create_text(x + dx, yy + dy, text=testo, fill=ombra, font=(FONT, 28, "bold"))
                c.create_text(x, yy, text=testo, fill=cc, font=(FONT, 28, "bold"))
                vivi.append((t0, x, y, testo, col))
        self._an_testi = vivi
        if vivi:
            self._an_att = True
        if self._an_att and self._an_job is None:
            self._an_job = self._an_root.after(33, self._an_tick)
        self._an_att = False

    def _an_tick(self):
        self._an_job = None
        try:
            self._an_rid()
        except Exception:
            pass


def icona(root, nome):
    """Imposta l'icona della finestra (logo del gioco)."""
    for dim in ("64x64", "48x48", "128x128", "32x32"):
        p = "/usr/share/icons/hicolor/%s/apps/%s.png" % (dim, nome)
        if os.path.exists(p):
            try:
                root._icona = tk.PhotoImage(file=p)
                root.iconphoto(True, root._icona)
                return
            except Exception:
                pass


def _salva_tema(k):
    try:
        os.makedirs(os.path.dirname(CONF), exist_ok=True)
        open(CONF, "w").write("tavolo=%s\nsuoni=%s\n" % (k, "on" if SUONI else "off"))
    except Exception:
        pass


def instala_tema(root, canvas, bottoni, tipi, ridisegna):
    """Aggiunge il selettore del tavolo (Maginat / Verde) accanto ai pulsanti."""
    global TEMA, PAL, BASE
    bar = next(iter(bottoni.values())).master
    mb = tk.Menubutton(bar, text=t("Tavolo", "Table", "Mesa") + " \u25be", relief="flat", bd=0, padx=10, pady=4, cursor="hand2", font=(FONT, 9))
    menu = tk.Menu(mb, tearoff=0, bd=0, font=(FONT, 9))
    mb["menu"] = menu
    var = tk.StringVar(value=TEMA)

    def stile():
        mb.configure(bg=PAL["alt"][0], fg="#ffffff", activebackground=PAL["alt"][1], activeforeground="#ffffff")
        menu.configure(bg=PAL["alt"][0], fg="#ffffff", activebackground=PAL["accent"], activeforeground=PAL["pri_fg"], selectcolor="#ffffff")

    def giu(w):
        yield w
        for f in w.winfo_children():
            yield from giu(f)

    def cambia():
        global TEMA, PAL, BASE
        k = var.get()
        if k not in TEMI or k == TEMA:
            return
        TEMA, PAL = k, TEMI[k]
        BASE = PAL["ui"]
        _salva_tema(k)
        for w in giu(root):
            cl = w.winfo_class()
            try:
                if cl in ("Frame", "Tk", "Toplevel"):
                    w.configure(bg=PAL["ui"])
                elif cl == "Label":
                    w.configure(bg=PAL["ui"])
                elif cl in ("Radiobutton", "Checkbutton"):
                    w.configure(bg=PAL["ui"], fg=PAL["testo"], selectcolor=PAL["sel"], activebackground=PAL["ui"], activeforeground="#ffffff")
            except Exception:
                pass
        for kk, bt in bottoni.items():
            on = str(bt.cget("state")) != "disabled"
            bottone(bt, tipi.get(kk, "alt"))
            stato_bottone(bt, tipi.get(kk, "alt"), on)
        canvas.configure(bg=PAL["outer"])
        stile()
        ridisegna()

    for k, lab in (("maginat", "Maginat"), ("verde", t("Verde", "Green", "Verde"))):
        menu.add_radiobutton(label=lab, variable=var, value=k, command=cambia)
    menu.add_separator()
    svar = tk.BooleanVar(value=SUONI)

    def suoni_cambia():
        global SUONI
        SUONI = svar.get()
        _salva_tema(TEMA)
        if SUONI:
            suona("tic")

    if _PLAYER:
        menu.add_checkbutton(label=t("Suoni", "Sounds", "Sonidos"), variable=svar, command=suoni_cambia)
    mb.grid(row=0, column=5, rowspan=2, padx=(12, 2))
    stile()
    canvas.configure(bg=PAL["outer"])
