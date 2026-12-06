/* maginat-battery-tray: battery icon for Maginat (GTK3, no icon theme needed)
 * License: GPL-2.0-or-later
 * Build: gcc -O2 -o maginat-battery-tray maginat-battery-tray.c $(pkg-config --cflags --libs gtk+-3.0)
 */
#include <gtk/gtk.h>
#include "maginat-glifi.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <dirent.h>

static int is_it(void) { const char *l = getenv("LANG"); return l && l[0] == 'i' && l[1] == 't'; }
static int is_es(void) { const char *l = getenv("LANG"); return l && l[0] == 'e' && l[1] == 's'; }
#define TR(en, it, es) (is_it() ? (it) : (is_es() ? (es) : (en)))

static GtkStatusIcon *icona;

static int leggi_file(const char *dir, const char *nome, char *out, size_t n)
{
    char p[400];
    FILE *f;
    snprintf(p, sizeof p, "/sys/class/power_supply/%s/%s", dir, nome);
    f = fopen(p, "r");
    if (!f) return 0;
    if (!fgets(out, (int)n, f)) { fclose(f); return 0; }
    fclose(f);
    out[strcspn(out, "\n")] = 0;
    return 1;
}

/* returns 1 if a system battery exists */
static int leggi(int *pct, char *stato, size_t n)
{
    DIR *d = opendir("/sys/class/power_supply");
    struct dirent *e;
    int trovata = 0;
    if (!d) return 0;
    while (!trovata && (e = readdir(d))) {
        char t[64], sc[64], cap[64];
        if (e->d_name[0] == '.') continue;
        if (!leggi_file(e->d_name, "type", t, sizeof t)) continue;
        if (strcmp(t, "Battery")) continue;
        if (leggi_file(e->d_name, "scope", sc, sizeof sc) && !strcmp(sc, "Device")) continue;
        if (!leggi_file(e->d_name, "capacity", cap, sizeof cap)) continue;
        *pct = atoi(cap);
        if (*pct < 0) *pct = 0;
        if (*pct > 100) *pct = 100;
        if (!leggi_file(e->d_name, "status", stato, n)) stato[0] = 0;
        trovata = 1;
    }
    closedir(d);
    return trovata;
}

static GdkPixbuf *disegna(int pct, int carica)
{
    return glifo_batteria(pct, carica);
}

static gboolean tick(gpointer d)
{
    int pct = 0, carica;
    char stato[64], tip[160];
    const char *s;
    GdkPixbuf *pb;
    (void)d;

    if (!leggi(&pct, stato, sizeof stato)) {
        gtk_status_icon_set_visible(icona, FALSE);
        return TRUE;
    }
    carica = !strcmp(stato, "Charging");
    if (carica) s = TR("charging", "in carica", "cargando");
    else if (!strcmp(stato, "Discharging")) s = TR("on battery", "a batteria", "con batería");
    else if (!strcmp(stato, "Full")) s = TR("full", "carica", "completa");
    else s = TR("not charging", "non in carica", "sin cargar");
    snprintf(tip, sizeof tip, "%s: %d%% (%s)", TR("Battery", "Batteria", "Batería"), pct, s);
    pb = disegna(pct, carica);
    gtk_status_icon_set_from_pixbuf(icona, pb);
    g_object_unref(pb);
    gtk_status_icon_set_tooltip_text(icona, tip);
    gtk_status_icon_set_visible(icona, TRUE);
    return TRUE;
}

static void clic(GtkStatusIcon *i, gpointer d)
{
    (void)i; (void)d;
    g_spawn_command_line_async("xfce4-power-manager-settings", NULL);
}

int main(int argc, char **argv)
{
    gtk_init(&argc, &argv);
    icona = gtk_status_icon_new();
    g_signal_connect(icona, "activate", G_CALLBACK(clic), NULL);
    gtk_status_icon_set_visible(icona, FALSE);
    tick(NULL);
    g_timeout_add_seconds(20, tick, NULL);
    gtk_main();
    return 0;
}
