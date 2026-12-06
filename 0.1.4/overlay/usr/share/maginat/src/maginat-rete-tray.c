/* Maginat - Copyright (C) 2026 Alessandro Pisanu ("Aleps31") - GPL-2.0-or-later
 * Icona di rete nella barra (Wi-Fi / cavo): si sposta come le altre icone.
 * Usa nmcli (NetworkManager). nm-applet resta attivo in secondo piano (password, VPN): qui si vede solo questa icona. */
#include <gtk/gtk.h>
#include "maginat-glifi.h"
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>
#include <unistd.h>

static GtkStatusIcon *icon;
static int menu_aperto = 0, lavoro = 0;
static char dev_wifi[40], dev_attivo[40], ssid_attivo[80], tip[200];

static int is_it(void) { const char *l = getenv("LANG"); return l && l[0] == 'i' && l[1] == 't'; }
static int is_es(void) { const char *l = getenv("LANG"); return l && l[0] == 'e' && l[1] == 's'; }
#define TR(en, it, es) (is_it() ? (it) : (is_es() ? (es) : (en)))

/* ---- nmcli ---- */
static char *nm(int *esito, ...)
{
    const char *argv[24];
    va_list ap;
    char *out = NULL, *err = NULL;
    int st = 0, i;
    argv[0] = "nmcli";
    va_start(ap, esito);
    for (i = 0; i < 22; i++) { argv[i + 1] = va_arg(ap, const char *); if (!argv[i + 1]) break; }
    va_end(ap);
    argv[22] = NULL;
    if (!g_spawn_sync(NULL, (char **)argv, NULL, G_SPAWN_SEARCH_PATH, NULL, NULL, &out, &err, &st, NULL)) {
        if (esito) *esito = -1;
        return NULL;
    }
    if (esito) *esito = g_spawn_check_wait_status(st, NULL) ? 0 : 1;
    if (esito && *esito && err && err[0] && !out) out = g_strdup(err);
    g_free(err);
    return out;
}

/* separa una riga "terse" di nmcli (campi divisi da ':', con \: e \\ come escape); ritorna il numero di campi */
static int campi(char *riga, char **f, int max)
{
    int n = 0;
    char *r = riga, *w = riga;
    f[n++] = w;
    while (*r) {
        if (*r == '\\' && r[1]) { *w++ = r[1]; r += 2; }
        else if (*r == ':' && n < max) { *w++ = 0; r++; f[n++] = w; }
        else *w++ = *r++;
    }
    *w = 0;
    return n;
}

typedef struct { char ssid[80]; int segnale; int sicura; int attiva; } Rete;
static Rete reti[16];
static int n_reti;

static void leggi_reti(void)
{
    char *o = nm(NULL, "-t", "-f", "IN-USE,SIGNAL,SECURITY,SSID", "dev", "wifi", "list", "--rescan", "no", NULL), **righe;
    int i, j, k;
    n_reti = 0;
    if (!o) return;
    righe = g_strsplit(o, "\n", -1);
    for (i = 0; righe[i]; i++) {
        char *f[4];
        Rete r;
        if (!righe[i][0] || campi(righe[i], f, 4) < 4 || !f[3][0]) continue;
        memset(&r, 0, sizeof r);
        g_strlcpy(r.ssid, f[3], sizeof r.ssid);
        r.segnale = atoi(f[1]);
        r.sicura = f[2][0] != 0 && strcmp(f[2], "--") != 0;
        r.attiva = f[0][0] == '*';
        for (k = 0; k < n_reti; k++) if (!strcmp(reti[k].ssid, r.ssid)) break;
        if (k < n_reti) {
            if (r.segnale > reti[k].segnale) { int a = reti[k].attiva; reti[k] = r; reti[k].attiva = a || r.attiva; }
            else reti[k].attiva |= r.attiva;
        } else if (n_reti < 16) reti[n_reti++] = r;
    }
    g_strfreev(righe);
    g_free(o);
    for (i = 0; i < n_reti; i++)           /* ordine: attiva, poi segnale */
        for (j = i + 1; j < n_reti; j++)
            if ((reti[j].attiva > reti[i].attiva) || (reti[j].attiva == reti[i].attiva && reti[j].segnale > reti[i].segnale)) {
                Rete t = reti[i]; reti[i] = reti[j]; reti[j] = t;
            }
}

/* ---- stato e icona ---- */
static int radio_wifi(void)
{
    char *o = nm(NULL, "radio", "wifi", NULL);
    int on = o && !strncmp(o, "enabled", 7);
    g_free(o);
    return on;
}

static void aggiorna(void)
{
    char *o, **righe;
    int i, wifi_ok = 0, cavo_ok = 0, ha_wifi = 0, connessione = 0, livello = 1, radio = 1;
    GdkPixbuf *pb;
    dev_wifi[0] = dev_attivo[0] = ssid_attivo[0] = 0;
    o = nm(NULL, "-t", "-f", "DEVICE,TYPE,STATE,CONNECTION", "dev", NULL);
    if (o) {
        righe = g_strsplit(o, "\n", -1);
        for (i = 0; righe[i]; i++) {
            char *f[4];
            int campi_n;
            if (!righe[i][0] || (campi_n = campi(righe[i], f, 4)) < 3) continue;
            if (!strcmp(f[1], "wifi")) {
                ha_wifi = 1;
                if (!dev_wifi[0]) g_strlcpy(dev_wifi, f[0], sizeof dev_wifi);
                if (!strcmp(f[2], "connected")) { wifi_ok = 1; g_strlcpy(dev_attivo, f[0], sizeof dev_attivo); if (campi_n >= 4) g_strlcpy(ssid_attivo, f[3], sizeof ssid_attivo); }
                if (!strncmp(f[2], "connecting", 10)) connessione = 1;
            } else if (!strcmp(f[1], "ethernet") && !strcmp(f[2], "connected")) {
                cavo_ok = 1;
                if (!dev_attivo[0]) g_strlcpy(dev_attivo, f[0], sizeof dev_attivo);
            }
        }
        g_strfreev(righe);
        g_free(o);
    }
    if (ha_wifi) radio = radio_wifi();
    if (wifi_ok) {
        int s = 0;
        char *l = nm(NULL, "-t", "-f", "IN-USE,SIGNAL", "dev", "wifi", "list", "--rescan", "no", NULL), **r2;
        if (l) {
            r2 = g_strsplit(l, "\n", -1);
            for (i = 0; r2[i]; i++) if (r2[i][0] == '*') { const char *p = strchr(r2[i], ':'); if (p && atoi(p + 1) > s) s = atoi(p + 1); }
            g_strfreev(r2);
            g_free(l);
        }
        livello = s >= 70 ? 3 : (s >= 45 ? 2 : 1);
        pb = glifo_rete_wifi(livello, 0);
        g_snprintf(tip, sizeof tip, "Wi-Fi: %s", ssid_attivo);
    } else if (cavo_ok) {
        pb = glifo_rete_cavo(1);
        g_snprintf(tip, sizeof tip, "%s", TR("Wired network connected", "Rete cablata collegata", "Red por cable conectada"));
    } else if (connessione) {
        pb = glifo_rete_wifi(0, 0);
        g_snprintf(tip, sizeof tip, "%s", TR("Connecting...", "Connessione in corso...", "Conectando..."));
    } else if (ha_wifi) {
        pb = glifo_rete_wifi(0, 1);
        g_snprintf(tip, sizeof tip, "%s", radio ? TR("Not connected (click to choose a Wi-Fi network)", "Non connesso (clic per scegliere una rete Wi-Fi)", "Sin conexión (clic para elegir una red Wi-Fi)")
                                                 : TR("Wi-Fi is off", "Wi-Fi spento", "Wi-Fi apagado"));
    } else {
        pb = glifo_rete_cavo(0);
        g_snprintf(tip, sizeof tip, "%s", TR("No network", "Nessuna rete", "Sin red"));
    }
    gtk_status_icon_set_from_pixbuf(icon, pb);
    g_object_unref(pb);
    gtk_status_icon_set_tooltip_text(icon, tip);
}

static gboolean giro(gpointer d)
{
    (void)d;
    if (!menu_aperto && !lavoro) aggiorna();
    return TRUE;
}

/* ---- azioni ---- */
typedef struct { char ssid[80]; int nuova; GPid pid; int fd_err; } Azione;

static void fine_azione(GPid pid, gint st, gpointer d)
{
    Azione *a = d;
    char buf[400] = "";
    ssize_t n = 0;
    if (a->fd_err >= 0) { n = read(a->fd_err, buf, sizeof buf - 1); if (n < 0) n = 0; buf[n] = 0; close(a->fd_err); }
    g_spawn_close_pid(pid);
    lavoro--;
    if (!g_spawn_check_wait_status(st, NULL)) {
        GtkWidget *dlg;
        if (a->nuova) { char *argv[] = {"nmcli", "con", "delete", "id", a->ssid, NULL}; g_spawn_async(NULL, argv, NULL, G_SPAWN_SEARCH_PATH, NULL, NULL, NULL, NULL); }
        dlg = gtk_message_dialog_new(NULL, 0, GTK_MESSAGE_ERROR, GTK_BUTTONS_OK, "%s %s", TR("Could not connect to", "Impossibile collegarsi a", "No se pudo conectar a"), a->ssid);
        gtk_message_dialog_format_secondary_text(GTK_MESSAGE_DIALOG(dlg), "%s", buf[0] ? buf : TR("Check the password and try again.", "Controlla la password e riprova.", "Comprueba la contraseña e inténtalo de nuevo."));
        gtk_dialog_run(GTK_DIALOG(dlg));
        gtk_widget_destroy(dlg);
    }
    g_free(a);
    aggiorna();
}

static void lancia(const char *ssid, int nuova, ...)
{
    char *argv[24];
    va_list ap;
    int i, fd = -1;
    GPid pid;
    Azione *a;
    argv[0] = "nmcli";
    va_start(ap, nuova);
    for (i = 0; i < 20; i++) { argv[i + 1] = va_arg(ap, char *); if (!argv[i + 1]) break; }
    va_end(ap);
    argv[21] = NULL;
    if (!g_spawn_async_with_pipes(NULL, argv, NULL, G_SPAWN_SEARCH_PATH | G_SPAWN_DO_NOT_REAP_CHILD, NULL, NULL, &pid, NULL, NULL, &fd, NULL)) return;
    a = g_new0(Azione, 1);
    g_strlcpy(a->ssid, ssid, sizeof a->ssid);
    a->nuova = nuova;
    a->fd_err = fd;
    lavoro++;
    gtk_status_icon_set_tooltip_text(icon, TR("Connecting...", "Connessione in corso...", "Conectando..."));
    g_child_watch_add(pid, fine_azione, a);
}

static int salvata(const char *ssid)
{
    char *o = nm(NULL, "-t", "-f", "NAME,TYPE", "con", NULL), **r;
    int i, trovata = 0;
    if (!o) return 0;
    r = g_strsplit(o, "\n", -1);
    for (i = 0; r[i]; i++) {
        char *f[2];
        if (r[i][0] && campi(r[i], f, 2) == 2 && !strcmp(f[0], ssid) && strstr(f[1], "wireless")) trovata = 1;
    }
    g_strfreev(r);
    g_free(o);
    return trovata;
}

static void cb_mostra_pw(GtkToggleButton *b, gpointer e)
{
    gtk_entry_set_visibility(GTK_ENTRY(e), gtk_toggle_button_get_active(b));
}

static void cb_rete(GtkMenuItem *it, gpointer d)
{
    const char *ssid = d;
    int i, sicura = 0, attiva = 0;
    for (i = 0; i < n_reti; i++) if (!strcmp(reti[i].ssid, ssid)) { sicura = reti[i].sicura; attiva = reti[i].attiva; }
    if (attiva) return;
    if (salvata(ssid)) { lancia(ssid, 0, "-w", "30", "con", "up", "id", ssid, NULL); return; }
    if (!sicura) { lancia(ssid, 1, "-w", "30", "dev", "wifi", "connect", ssid, NULL); return; }
    {
        GtkWidget *dlg = gtk_dialog_new_with_buttons(TR("Wi-Fi password", "Password Wi-Fi", "Contraseña Wi-Fi"), NULL, GTK_DIALOG_MODAL,
                                                     TR("Cancel", "Annulla", "Cancelar"), GTK_RESPONSE_CANCEL, TR("Connect", "Collega", "Conectar"), GTK_RESPONSE_OK, NULL);
        GtkWidget *box = gtk_dialog_get_content_area(GTK_DIALOG(dlg)), *lab, *ent, *chk;
        char txt[160];
        g_snprintf(txt, sizeof txt, "%s %s", TR("Password for", "Password per", "Contraseña para"), ssid);
        lab = gtk_label_new(txt);
        ent = gtk_entry_new();
        gtk_entry_set_visibility(GTK_ENTRY(ent), FALSE);
        gtk_entry_set_activates_default(GTK_ENTRY(ent), TRUE);
        chk = gtk_check_button_new_with_label(TR("Show password", "Mostra password", "Mostrar contraseña"));
        g_signal_connect(chk, "toggled", G_CALLBACK(cb_mostra_pw), ent);
        gtk_container_set_border_width(GTK_CONTAINER(box), 12);
        gtk_box_set_spacing(GTK_BOX(box), 8);
        gtk_box_pack_start(GTK_BOX(box), lab, FALSE, FALSE, 0);
        gtk_box_pack_start(GTK_BOX(box), ent, FALSE, FALSE, 0);
        gtk_box_pack_start(GTK_BOX(box), chk, FALSE, FALSE, 0);
        gtk_dialog_set_default_response(GTK_DIALOG(dlg), GTK_RESPONSE_OK);
        gtk_widget_show_all(dlg);
        if (gtk_dialog_run(GTK_DIALOG(dlg)) == GTK_RESPONSE_OK && gtk_entry_get_text(GTK_ENTRY(ent))[0]) {
            char pw[200];
            g_strlcpy(pw, gtk_entry_get_text(GTK_ENTRY(ent)), sizeof pw);
            gtk_widget_destroy(dlg);
            lancia(ssid, 1, "-w", "30", "dev", "wifi", "connect", ssid, "password", pw, NULL);
            return;
        }
        gtk_widget_destroy(dlg);
    }
}

static void cb_radio(GtkCheckMenuItem *it, gpointer d)
{
    nm(NULL, "radio", "wifi", gtk_check_menu_item_get_active(it) ? "on" : "off", NULL);
    aggiorna();
}

static void cb_disconnetti(GtkMenuItem *it, gpointer d)
{
    if (dev_attivo[0]) nm(NULL, "dev", "disconnect", dev_attivo, NULL);
    aggiorna();
}

static void cb_impostazioni(GtkMenuItem *it, gpointer d)
{
    g_spawn_command_line_async("nm-connection-editor", NULL);
}

static void chiuso(GtkMenuShell *m, gpointer d)
{
    menu_aperto = 0;
    aggiorna();
}

static GtkWidget *voce(GtkWidget *menu, const char *testo, GCallback cb, gpointer dati, int sensibile)
{
    GtkWidget *it = gtk_menu_item_new_with_label(testo);
    if (cb) g_signal_connect(it, "activate", cb, dati);
    gtk_widget_set_sensitive(it, sensibile);
    gtk_menu_shell_append(GTK_MENU_SHELL(menu), it);
    return it;
}

static void mostra_menu(GtkStatusIcon *i, guint button, guint tempo)
{
    GtkWidget *menu = gtk_menu_new(), *it;
    int k, radio;
    char buf[200];
    static char nomi[16][80];

    menu_aperto = 1;
    { char *argv[] = {"nmcli", "dev", "wifi", "rescan", NULL}; g_spawn_async(NULL, argv, NULL, G_SPAWN_SEARCH_PATH, NULL, NULL, NULL, NULL); }
    aggiorna();
    radio = dev_wifi[0] ? radio_wifi() : 0;
    leggi_reti();
    if (!dev_wifi[0]) {
        voce(menu, TR("No Wi-Fi adapter", "Nessuna scheda Wi-Fi", "Ninguna tarjeta Wi-Fi"), NULL, NULL, 0);
    } else {
        it = gtk_check_menu_item_new_with_label(TR("Wi-Fi on", "Wi-Fi acceso", "Wi-Fi activado"));
        gtk_check_menu_item_set_active(GTK_CHECK_MENU_ITEM(it), radio);
        g_signal_connect(it, "toggled", G_CALLBACK(cb_radio), NULL);
        gtk_menu_shell_append(GTK_MENU_SHELL(menu), it);
        gtk_menu_shell_append(GTK_MENU_SHELL(menu), gtk_separator_menu_item_new());
        if (radio && !n_reti) voce(menu, TR("No networks found yet...", "Nessuna rete trovata (riprova tra poco)", "Ninguna red encontrada (inténtalo en un momento)"), NULL, NULL, 0);
        for (k = 0; radio && k < n_reti && k < 12; k++) {
            g_strlcpy(nomi[k], reti[k].ssid, sizeof nomi[k]);
            g_snprintf(buf, sizeof buf, "%s%s   %d%%%s", reti[k].attiva ? "✔  " : "", reti[k].ssid, reti[k].segnale, reti[k].sicura ? "   🔒" : "");
            voce(menu, buf, G_CALLBACK(cb_rete), nomi[k], 1);
        }
        if (radio && n_reti) gtk_menu_shell_append(GTK_MENU_SHELL(menu), gtk_separator_menu_item_new());
    }
    if (dev_attivo[0]) voce(menu, TR("Disconnect", "Disconnetti", "Desconectar"), G_CALLBACK(cb_disconnetti), NULL, 1);
    if (g_find_program_in_path("nm-connection-editor"))
        voce(menu, TR("Network settings...", "Impostazioni di rete...", "Ajustes de red..."), G_CALLBACK(cb_impostazioni), NULL, 1);
    g_signal_connect(menu, "deactivate", G_CALLBACK(chiuso), NULL);
    gtk_widget_show_all(menu);
    gtk_menu_popup(GTK_MENU(menu), NULL, NULL, gtk_status_icon_position_menu, i, button, tempo);
}

static void cb_popup(GtkStatusIcon *i, guint button, guint tempo, gpointer d) { (void)d; mostra_menu(i, button, tempo); }
static void cb_activate(GtkStatusIcon *i, gpointer d) { (void)d; mostra_menu(i, 0, gtk_get_current_event_time()); }

int main(int argc, char **argv)
{
    gtk_init(&argc, &argv);
    icon = gtk_status_icon_new();
    aggiorna();
    g_signal_connect(icon, "activate", G_CALLBACK(cb_activate), NULL);
    g_signal_connect(icon, "popup-menu", G_CALLBACK(cb_popup), NULL);
    gtk_status_icon_set_visible(icon, TRUE);
    g_timeout_add_seconds(4, giro, NULL);
    gtk_main();
    return 0;
}
