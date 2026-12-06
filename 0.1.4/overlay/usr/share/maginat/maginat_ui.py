# Maginat - Copyright (C) 2026 Alessandro Pisanu ("Aleps31") - GPL-2.0 (see /usr/share/licenses/COPYRIGHT)
# Piccola libreria grafica (Tkinter) per le finestre di Maginat: stesso aspetto ovunque.
import os
import tkinter as tk
from tkinter import font as tkfont

BLU = "#2f6fd6"; BLU_H = "#4a86e8"; BLU_SC = "#1d3f87"; BLU_CH = "#e8f0fd"
BG = "#ffffff"; HDR = "#f4f7fb"; FT = "#fafbfd"; LINE = "#dde3ec"; LINE2 = "#e5e9f0"
TXT = "#1c2433"; SUB = "#667085"; GRIGIO = "#8893a6"; VERDE = "#2c9d52"; VERDE_CH = "#e5f6ea"
UI = "/usr/share/maginat/ui"
FAMIGLIA = "DejaVu Sans"
_f = {}
NERO = False


def stile_nero():
    """Aspetto 'serif nero': font Liberation Serif (stile Times New Roman) e testi neri. Solo per le app che lo chiamano."""
    global NERO, FAMIGLIA, TXT, SUB, GRIGIO, BLU_SC
    NERO = True
    FAMIGLIA = "Liberation Serif"
    TXT = SUB = GRIGIO = BLU_SC = "#000000"
    _f.clear()


def lingua():
    try:
        L = open("/etc/maginat-lang").read().strip()
    except OSError:
        L = ""
    if not L:
        try:
            for w in open("/proc/cmdline").read().split():
                if w.startswith("maginat.lang="):
                    L = w.split("=", 1)[1]
        except OSError:
            pass
    if not L:
        L = os.environ.get("LANG", "")
    return "it" if L.startswith("it") else ("es" if L.startswith("es") else "en")


LG = lingua()


def t(it, en, es=None):
    return it if LG == "it" else (es if (LG == "es" and es) else en)


def font(px=13, bold=False):
    k = (px, bold)
    if k not in _f:
        _f[k] = tkfont.Font(family=FAMIGLIA, size=-(px + 2 if NERO else px), weight="bold" if bold else "normal")
    return _f[k]


def rrect(c, x1, y1, x2, y2, r, **kw):
    r = min(r, (x2 - x1) / 2, (y2 - y1) / 2)
    p = [x1 + r, y1, x2 - r, y1, x2, y1, x2, y1 + r, x2, y2 - r, x2, y2, x2 - r, y2,
         x1 + r, y2, x1, y2, x1, y2 - r, x1, y1 + r, x1, y1]
    return c.create_polygon(p, smooth=True, splinesteps=16, **kw)


def immagine(nome):
    try:
        return tk.PhotoImage(file=os.path.join(UI, nome))
    except tk.TclError:
        return None


def finestra(titolo, w, h, ridimensiona=False, padre=None):
    r = tk.Toplevel(padre) if padre else tk.Tk()
    r.title(titolo)
    r.configure(bg=BG)
    try:
        r._ico = tk.PhotoImage(file="/usr/share/pixmaps/maginat.png")
        r.iconphoto(True, r._ico)
    except tk.TclError:
        pass
    sw, sh = r.winfo_screenwidth(), r.winfo_screenheight()
    r.geometry("%dx%d+%d+%d" % (w, h, max(0, (sw - w) // 2), max(0, (sh - h) // 3)))
    r.resizable(ridimensiona, ridimensiona)
    return r


class Bottone(tk.Canvas):
    """Bottone arrotondato. tipo: 'pieno' (blu), 'bordo' (solo contorno), 'tenue' (grigio chiaro)."""
    def __init__(self, master, testo, comando=None, tipo="bordo", larghezza=None, altezza=32, sfondo=BG, px=13):
        f = font(px, tipo == "pieno")
        w = larghezza or f.measure(testo) + 36
        super().__init__(master, width=w, height=altezza, highlightthickness=0, bg=sfondo, cursor="hand2")
        self.w, self.h, self.tipo, self.testo, self.cmd, self.f = w, altezza, tipo, testo, comando, f
        self.attivo = True
        self.sopra = False
        self.disegna()
        self.bind("<Enter>", lambda e: self._hover(True))
        self.bind("<Leave>", lambda e: self._hover(False))
        self.bind("<ButtonRelease-1>", self._click)

    def disegna(self):
        self.delete("all")
        if not self.attivo:
            fill, line, fg = "#eef1f6", "#d5dbe6", "#a3acbd"
        elif self.tipo == "pieno":
            fill = BLU_H if self.sopra else BLU; line = fill; fg = "#ffffff"
        elif self.tipo == "tenue":
            fill = "#e3e9f3" if self.sopra else "#eef2f8"; line = fill; fg = TXT
        else:
            fill = BLU_CH if self.sopra else BG; line = BLU; fg = BLU
        if NERO and self.attivo:
            if self.tipo == "pieno":
                fill = "#c9d9f8" if self.sopra else "#dbe6fb"
            else:
                fill = "#eef2f8" if self.sopra else "#ffffff"
            line = fg = "#000000"
        rrect(self, 1, 1, self.w - 1, self.h - 1, 8, fill=fill, outline=line, width=1)
        self.create_text(self.w / 2, self.h / 2, text=self.testo, font=self.f, fill=fg)

    def _hover(self, v):
        self.sopra = v
        self.disegna()

    def _click(self, e):
        if self.attivo and 0 <= e.x <= self.w and 0 <= e.y <= self.h and self.cmd:
            self.cmd()

    def imposta(self, testo=None, attivo=None, tipo=None):
        if testo is not None: self.testo = testo
        if attivo is not None:
            self.attivo = attivo
            self.config(cursor="hand2" if attivo else "arrow")
        if tipo is not None: self.tipo = tipo
        self.disegna()


def intestazione(parent, titolo, sottotitolo=None, logo="logo-40.png"):
    fr = tk.Frame(parent, bg=HDR)
    fr.pack(fill="x")
    tk.Frame(parent, bg=LINE, height=1).pack(fill="x")
    img = immagine(logo)
    if img:
        fr._img = img
        tk.Label(fr, image=img, bg=HDR).pack(side="left", padx=(16, 10), pady=10)
    col = tk.Frame(fr, bg=HDR)
    col.pack(side="left", pady=10)
    tk.Label(col, text=titolo, font=font(16, True), fg=BLU_SC, bg=HDR).pack(anchor="w")
    if sottotitolo:
        tk.Label(col, text=sottotitolo, font=font(12), fg=SUB, bg=HDR).pack(anchor="w")
    return fr


def piede(parent, bg=FT):
    tk.Frame(parent, bg=LINE2, height=1).pack(fill="x", side="bottom")
    fr = tk.Frame(parent, bg=bg)
    fr.pack(fill="x", side="bottom")
    return fr


def barra_bottoni(parent, bottoni):
    """bottoni: lista di (testo, comando, tipo), l'ultimo e' il piu' a destra. Ritorna i Bottone."""
    fr = piede(parent)
    out = []
    for i, (testo, cmd, tipo) in enumerate(reversed(bottoni)):
        b = Bottone(fr, testo, cmd, tipo, sfondo=FT)
        b.pack(side="right", padx=(8, 16) if i == 0 else (8, 0), pady=12)
        out.append(b)
    return out


def dialogo(padre, titolo, testo, bottoni, icona=None, larghezza=420):
    """Finestrella di messaggio. bottoni: [(testo, valore, tipo)]. Ritorna il valore scelto."""
    d = finestra(titolo, larghezza, 100, padre=padre)
    if padre is not None and padre.winfo_viewable():
        d.transient(padre)
    ris = {"v": None}
    corpo = tk.Frame(d, bg=BG)
    corpo.pack(fill="both", expand=True, padx=22, pady=(20, 12))
    if icona:
        cv = tk.Canvas(corpo, width=44, height=44, bg=BG, highlightthickness=0)
        cv.pack(side="left", anchor="n", padx=(0, 14))
        col = {"ok": (VERDE_CH, VERDE, "✔"), "avviso": ("#fff3dc", "#d98a10", "!"), "errore": ("#fde8e8", "#d33", "✕"), "info": (BLU_CH, BLU, "i")}[icona]
        cv.create_oval(2, 2, 42, 42, fill=col[0], outline="")
        cv.create_text(22, 22, text=col[2], fill=col[1], font=font(20, True))
    lb = tk.Label(corpo, text=testo, font=font(13), fg=TXT, bg=BG, justify="left", wraplength=larghezza - (110 if icona else 60))
    lb.pack(side="left", anchor="w")
    fr = tk.Frame(d, bg=FT)
    fr.pack(fill="x", side="bottom")
    tk.Frame(d, bg=LINE2, height=1).pack(fill="x", side="bottom")
    def sc(v):
        ris["v"] = v
        d.destroy()
    for testo_b, val, tipo in reversed(bottoni):
        Bottone(fr, testo_b, lambda v=val: sc(v), tipo, sfondo=FT).pack(side="right", padx=(8, 16) if val == bottoni[-1][1] else (8, 0), pady=12)
    d.update_idletasks()
    h = d.winfo_reqheight()
    d.geometry("%dx%d" % (larghezza, h))
    d.protocol("WM_DELETE_WINDOW", lambda: sc(None))
    d.grab_set()
    d.wait_window()
    return ris["v"]


def internet_ok(host="dl.flathub.org", porta=443):
    import socket
    try:
        socket.create_connection((host, porta), timeout=8).close()
        return True
    except OSError:
        return False


def esegui(padre, titolo, sottotitolo, cmd, env=None, alla_fine=None, filtro=None):
    """Esegue un comando e ne mostra l'uscita in una finestra, finche' non finisce."""
    import queue, subprocess, threading
    d = finestra(titolo, 660, 400, True, padre=padre)
    if padre:
        d.transient(padre)
    intestazione(d, titolo, sottotitolo)
    chiudi = barra_bottoni(d, [(t("Chiudi", "Close", "Cerrar"), d.destroy, "pieno")])[0]
    chiudi.imposta(attivo=False)
    fr = tk.Frame(d, bg=BG)
    fr.pack(fill="both", expand=True, padx=14, pady=10)
    tx = tk.Text(fr, bg="#f7f9fc", fg=TXT, relief="flat", font=("DejaVu Sans Mono", -12), wrap="word",
                 highlightthickness=1, highlightbackground=LINE, padx=8, pady=6)
    tx.pack(fill="both", expand=True)
    q = queue.Queue()

    def lavoro():
        try:
            p = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, env=env, text=True, bufsize=1)
            for riga in p.stdout:
                if not (filtro and filtro in riga):
                    q.put(riga)
            p.wait()
        except OSError as e:
            q.put(str(e) + "\n")
        q.put(None)
    threading.Thread(target=lavoro, daemon=True).start()

    def poll():
        try:
            while True:
                r = q.get_nowait()
                if r is None:
                    tx.insert("end", "\n" + t("Finito.", "Finished.", "Terminado.") + "\n")
                    tx.see("end")
                    chiudi.imposta(attivo=True)
                    if alla_fine:
                        alla_fine()
                    return
                tx.insert("end", r.replace("\r", "\n"))
                tx.see("end")
        except queue.Empty:
            pass
        d.after(120, poll)
    poll()
    d.wait_window()


def password(padre, titolo, testo):
    """Chiede una password. Ritorna il testo o None se annullato."""
    d = finestra(titolo, 380, 100, padre=padre)
    if padre is not None and padre.winfo_viewable():
        d.transient(padre)
    ris = {"v": None}
    corpo = tk.Frame(d, bg=BG)
    corpo.pack(fill="x", padx=22, pady=(20, 8))
    tk.Label(corpo, text=testo, font=font(13), fg=TXT, bg=BG, anchor="w").pack(fill="x")
    cv = tk.Canvas(corpo, width=334, height=36, bg=BG, highlightthickness=0)
    cv.pack(pady=(10, 4))
    rrect(cv, 1, 1, 333, 35, 9, fill="#ffffff", outline=BLU)
    e = tk.Entry(cv, show="•", relief="flat", bd=0, bg="#ffffff", fg=TXT, insertbackground=TXT, font=font(14), highlightthickness=0)
    cv.create_window(12, 18, window=e, anchor="w", width=310, height=24)

    def ok(*_):
        ris["v"] = e.get()
        d.destroy()
    barra_bottoni(d, [(t("Annulla", "Cancel", "Cancelar"), d.destroy, "bordo"), ("OK", ok, "pieno")])
    e.bind("<Return>", ok)
    d.bind("<Escape>", lambda ev: d.destroy())
    d.update_idletasks()
    d.geometry("380x%d" % d.winfo_reqheight())
    e.focus_force()
    d.grab_set()
    d.wait_window()
    return ris["v"]


# ---- elementi grafici arrotondati (0.1.4+) ----
def campo_testo(master, variabile, larghezza=300, altezza=36, sfondo=BG):
    """Campo di testo arrotondato. Ritorna (canvas, entry)."""
    cv = tk.Canvas(master, width=larghezza, height=altezza, bg=sfondo, highlightthickness=0)
    rrect(cv, 1, 1, larghezza - 1, altezza - 1, 10, fill="#ffffff", outline="#000000" if NERO else BLU)
    e = tk.Entry(cv, textvariable=variabile, relief="flat", bd=0, bg="#ffffff", fg=TXT, insertbackground=TXT, font=font(14), highlightthickness=0)
    cv.create_window(12, altezza // 2, window=e, anchor="w", width=larghezza - 24, height=altezza - 12)
    return cv, e


def segno(c, cx, cy, r, ok=True):
    """Cerchio con segno di spunta (ok) o croce (errore), disegnato a mano."""
    col = "#2c9d52" if ok else "#d33a3a"
    c.create_oval(cx - r, cy - r, cx + r, cy + r, fill=col, outline="")
    k = r * 0.42
    if ok:
        c.create_line(cx - k, cy + k * 0.05, cx - k * 0.25, cy + k * 0.75, cx + k, cy - k * 0.65, fill="#ffffff", width=max(2, int(r * 0.16)), capstyle="round", joinstyle="round")
    else:
        c.create_line(cx - k, cy - k, cx + k, cy + k, fill="#ffffff", width=max(2, int(r * 0.16)), capstyle="round")
        c.create_line(cx - k, cy + k, cx + k, cy - k, fill="#ffffff", width=max(2, int(r * 0.16)), capstyle="round")


class Riga(tk.Canvas):
    """Riga-scheda arrotondata e cliccabile. La disegna la funzione 'disegna(canvas, w, h, stato)' passata dall'app."""
    def __init__(self, master, altezza, disegna, scegli=None, doppio=None, sfondo=BG):
        super().__init__(master, height=altezza, bg=sfondo, highlightthickness=0, cursor="hand2")
        self.h, self.dis, self.scegli = altezza, disegna, scegli
        self.sel = False
        self.sopra = False
        self.bind("<Configure>", lambda e: self.ridisegna())
        self.bind("<Enter>", lambda e: self._ov(True))
        self.bind("<Leave>", lambda e: self._ov(False))
        self.bind("<Button-1>", lambda e: scegli(self) if scegli else None)
        if doppio:
            self.bind("<Double-Button-1>", lambda e: doppio(self))

    def _ov(self, v):
        self.sopra = v
        self.ridisegna()

    def imposta(self, sel):
        self.sel = sel
        self.ridisegna()

    def ridisegna(self):
        self.delete("all")
        w = max(self.winfo_width(), 60)
        fill = BLU_CH if self.sel else ("#f4f7fb" if self.sopra else BG)
        line = "#000000" if self.sel else (GRIGIO if self.sopra else LINE)
        rrect(self, 2, 2, w - 2, self.h - 2, 13, fill=fill, outline=line, width=2 if self.sel else 1)
        self.dis(self, w, self.h, self.sel)


class Scheda(tk.Canvas):
    """Scheda arrotondata con sfondo e bordo. Il contenuto va in self.corpo. auto=True: l'altezza segue il contenuto."""
    def __init__(self, master, sfondo=BG, fill="#ffffff", bordo=LINE, auto=True, m=10):
        super().__init__(master, bg=sfondo, highlightthickness=0, height=40)
        self.fill, self.bordo, self.auto, self.m = fill, bordo, auto, m
        self.corpo = tk.Frame(self, bg=fill)
        self.win = self.create_window(m, m, window=self.corpo, anchor="nw")
        self.bind("<Configure>", lambda e: self._ridisegna())
        if auto:
            self.corpo.bind("<Configure>", lambda e: self.config(height=self.corpo.winfo_reqheight() + 2 * m))

    def _ridisegna(self):
        self.delete("bg")
        w, h = self.winfo_width(), self.winfo_height()
        i = rrect(self, 1, 1, w - 1, h - 1, 14, fill=self.fill, outline=self.bordo, tags="bg")
        self.tag_lower("bg")
        self.itemconfigure(self.win, width=max(w - 2 * self.m, 10), **({} if self.auto else {"height": max(h - 2 * self.m, 10)}))


def numero(master, n, sfondo=BG, r=13):
    """Pallino numerato per i titoli delle sezioni."""
    cv = tk.Canvas(master, width=2 * r + 2, height=2 * r + 2, bg=sfondo, highlightthickness=0)
    cv.create_oval(1, 1, 2 * r + 1, 2 * r + 1, fill="#000000" if NERO else BLU, outline="")
    cv.create_text(r + 1, r + 1, text=str(n), fill="#ffffff", font=font(13, True))
    return cv


def icona_usb(c, x, y, w=30, h=44, col="#000000", sfondo="#ffffff"):
    """Disegno di una chiavetta USB (corpo arrotondato + connettore)."""
    c.create_rectangle(x + w * 0.22, y, x + w * 0.78, y + h * 0.28, fill="#c7d0de", outline=col, width=1)
    c.create_rectangle(x + w * 0.36, y + h * 0.06, x + w * 0.46, y + h * 0.14, fill=col, outline="")
    c.create_rectangle(x + w * 0.54, y + h * 0.06, x + w * 0.64, y + h * 0.14, fill=col, outline="")
    rrect(c, x, y + h * 0.26, x + w, y + h, 7, fill="#2f6fd6", outline=col, width=1)
    c.create_oval(x + w * 0.38, y + h * 0.58, x + w * 0.62, y + h * 0.78, fill=sfondo, outline="")
