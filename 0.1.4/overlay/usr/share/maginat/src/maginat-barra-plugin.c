/* maginat-barra-plugin: plugin del pannello Xfce che ospita le icone di stato di Maginat (volume, luminosita,
 * Bluetooth, batteria, widget). Ogni icona e' un elemento del pannello a se': si sposta con
 * tasto destro > Sposta (o dalle impostazioni del pannello) come l'orologio o le notifiche.
 * Licenza: GPL-2.0-or-later
 */
#include <gtk/gtk.h>
#include <gdk/gdk.h>
#include <libxfce4panel/libxfce4panel.h>
#include <string.h>
#include <stdlib.h>
#include <math.h>

#include "maginat-barra.h"
#undef GtkStatusIcon
#undef gtk_status_icon_new
#undef gtk_status_icon_set_from_pixbuf
#undef gtk_status_icon_set_from_icon_name
#undef gtk_status_icon_set_tooltip_text
#undef gtk_status_icon_set_visible
#undef gtk_status_icon_get_visible
#undef gtk_status_icon_get_geometry
#undef gtk_status_icon_position_menu

int vol_main(int argc, char **argv);
int lum_main(int argc, char **argv);
int bt_main(int argc, char **argv);
int batt_main(int argc, char **argv);
int wid_main(int argc, char **argv);
int stamp_main(int argc, char **argv);
int rete_main(int argc, char **argv);
int usb_main(int argc, char **argv);
int icone_main(int argc, char **argv);

static GtkWidget *barra_box;          /* contenitore dell'elemento in costruzione */
static GtkWidget *barra_elemento;     /* l'elemento (plugin) in costruzione */
static XfcePanelPlugin *barra_plugin;
int maginat_barra_px = 22;            /* lato delle icone in pixel (letto anche dai moduli) */
#define barra_px maginat_barra_px
static const char *barra_modulo = "x";
static int barra_n;
static GList *barra_icone;            /* MaginatSI* di tutti gli elementi */

struct _MaginatSI {
    GObject parent;
    GtkWidget *evento, *img, *elemento;
    char *id;
    GdkPixbuf *pb;
    char *nome_icona;
};
typedef struct { GObjectClass parent; } MaginatSIClass;
G_DEFINE_TYPE(MaginatSI, maginat_si, G_TYPE_OBJECT)

enum { SIG_ACTIVATE, SIG_POPUP, SIG_SCROLL, SIG_N };
static guint sig[SIG_N];

static void maginat_si_init(MaginatSI *s) { (void)s; }
static void maginat_si_class_init(MaginatSIClass *k)
{
    sig[SIG_ACTIVATE] = g_signal_new("activate", G_TYPE_FROM_CLASS(k), G_SIGNAL_RUN_LAST, 0, NULL, NULL, NULL, G_TYPE_NONE, 0);
    sig[SIG_POPUP] = g_signal_new("popup-menu", G_TYPE_FROM_CLASS(k), G_SIGNAL_RUN_LAST, 0, NULL, NULL, NULL, G_TYPE_NONE, 2, G_TYPE_UINT, G_TYPE_UINT);
    sig[SIG_SCROLL] = g_signal_new("scroll-event", G_TYPE_FROM_CLASS(k), G_SIGNAL_RUN_LAST, 0, g_signal_accumulator_true_handled, NULL, NULL, G_TYPE_BOOLEAN, 1, G_TYPE_POINTER);
}

/* ---------- aspetto ---------- */

static void ridisegna(MaginatSI *s)
{
    if (s->nome_icona) {
        gtk_image_set_from_icon_name(GTK_IMAGE(s->img), s->nome_icona, GTK_ICON_SIZE_LARGE_TOOLBAR);
        gtk_image_set_pixel_size(GTK_IMAGE(s->img), barra_px);
    } else if (s->pb) {
        GdkPixbuf *p = s->pb;
        if (gdk_pixbuf_get_width(p) != barra_px || gdk_pixbuf_get_height(p) != barra_px)
            p = gdk_pixbuf_scale_simple(s->pb, barra_px, barra_px, GDK_INTERP_BILINEAR);
        else
            g_object_ref(p);
        gtk_image_set_from_pixbuf(GTK_IMAGE(s->img), p);
        g_object_unref(p);
    }
}

/* Clic sinistro = attiva (menu o cursore); clic centrale = azione rapida (es. muto);
 * clic destro = menu dell'elemento del pannello (Sposta, Rimuovi...), gestito da Xfce. */
static gboolean evento_rilasciato(GtkWidget *w, GdkEventButton *e, gpointer d)
{
    MaginatSI *s = d;
    if (e->button == 1) { g_signal_emit(s, sig[SIG_ACTIVATE], 0); return TRUE; }
    if (e->button == 2) { g_signal_emit(s, sig[SIG_POPUP], 0, 2u, (guint)e->time); return TRUE; }
    return FALSE;
}

static gboolean evento_premuto(GtkWidget *w, GdkEventButton *e, gpointer d)
{
    return e->button == 1 || e->button == 2;
}

static gboolean evento_scorri(GtkWidget *w, GdkEventScroll *e, gpointer d)
{
    gboolean r = FALSE;
    g_signal_emit(d, sig[SIG_SCROLL], 0, (gpointer)e, &r);
    return r;
}

/* ---------- API compatibile con GtkStatusIcon ---------- */

static void aggiorna_visibilita(MaginatSI *s)
{
    GList *c;
    gboolean qualcuna = FALSE;
    if (!s->elemento) return;
    for (c = barra_icone; c; c = c->next) {
        MaginatSI *t = c->data;
        if (t->elemento == s->elemento && gtk_widget_get_visible(t->evento)) qualcuna = TRUE;
    }
    if (qualcuna) gtk_widget_show(s->elemento); else gtk_widget_hide(s->elemento);
}

MaginatSI *maginat_si_new(void)
{
    MaginatSI *s = g_object_new(maginat_si_get_type(), NULL);
    s->evento = gtk_event_box_new();
    gtk_event_box_set_visible_window(GTK_EVENT_BOX(s->evento), FALSE);
    s->img = gtk_image_new();
    gtk_container_add(GTK_CONTAINER(s->evento), s->img);
    gtk_widget_add_events(s->evento, GDK_BUTTON_PRESS_MASK | GDK_BUTTON_RELEASE_MASK | GDK_SCROLL_MASK);
    s->id = g_strdup_printf("%s-%d", barra_modulo, barra_n++);
    s->elemento = barra_elemento;
    g_signal_connect(s->evento, "button-press-event", G_CALLBACK(evento_premuto), s);
    g_signal_connect(s->evento, "button-release-event", G_CALLBACK(evento_rilasciato), s);
    g_signal_connect(s->evento, "scroll-event", G_CALLBACK(evento_scorri), s);
    gtk_widget_show_all(s->evento);
    if (barra_box) gtk_box_pack_start(GTK_BOX(barra_box), s->evento, FALSE, FALSE, 0);
    barra_icone = g_list_append(barra_icone, s);
    aggiorna_visibilita(s);
    return s;
}

void maginat_si_set_from_pixbuf(MaginatSI *s, GdkPixbuf *pb)
{
    g_free(s->nome_icona); s->nome_icona = NULL;
    if (s->pb) g_object_unref(s->pb);
    s->pb = pb ? g_object_ref(pb) : NULL;
    ridisegna(s);
}

void maginat_si_set_from_icon_name(MaginatSI *s, const gchar *nome)
{
    if (s->nome_icona && nome && strcmp(s->nome_icona, nome) == 0) return;
    g_free(s->nome_icona);
    s->nome_icona = g_strdup(nome);
    ridisegna(s);
}

void maginat_si_set_tooltip_text(MaginatSI *s, const gchar *testo)
{
    gtk_widget_set_tooltip_text(s->evento, testo);
}

void maginat_si_set_visible(MaginatSI *s, gboolean v)
{
    if (v) gtk_widget_show(s->evento); else gtk_widget_hide(s->evento);
    aggiorna_visibilita(s);
}

gboolean maginat_si_get_visible(MaginatSI *s)
{
    return gtk_widget_get_visible(s->evento);
}

gboolean maginat_si_get_geometry(MaginatSI *s, GdkScreen **sc, GdkRectangle *a, GtkOrientation *o)
{
    GdkWindow *w = gtk_widget_get_window(s->evento);
    GtkAllocation al;
    int ox, oy;
    if (!w) return FALSE;
    gdk_window_get_origin(w, &ox, &oy);
    gtk_widget_get_allocation(s->evento, &al);
    if (!gtk_widget_get_has_window(s->evento)) { ox += al.x; oy += al.y; }
    if (sc) *sc = gtk_widget_get_screen(s->evento);
    if (a) { a->x = ox; a->y = oy; a->width = al.width; a->height = al.height; }
    if (o) {
        GtkWidget *p = gtk_widget_get_parent(s->evento);
        *o = (p && GTK_IS_ORIENTABLE(p)) ? gtk_orientable_get_orientation(GTK_ORIENTABLE(p)) : GTK_ORIENTATION_HORIZONTAL;
    }
    return TRUE;
}

void maginat_si_position_menu(GtkMenu *m, gint *x, gint *y, gboolean *push_in, gpointer dati)
{
    MaginatSI *s = dati;
    GdkRectangle a;
    GdkScreen *sc;
    GtkOrientation o;
    GtkRequisition r;
    GdkRectangle mon;
    int mn;
    gtk_widget_get_preferred_size(GTK_WIDGET(m), NULL, &r);
    if (!maginat_si_get_geometry(s, &sc, &a, &o)) { *x = 0; *y = 0; *push_in = TRUE; return; }
    mn = gdk_screen_get_monitor_at_point(sc, a.x, a.y);
    gdk_screen_get_monitor_geometry(sc, mn, &mon);
    if (o == GTK_ORIENTATION_HORIZONTAL) {
        *x = a.x;
        *y = (a.y + a.height + r.height <= mon.y + mon.height) ? a.y + a.height : a.y - r.height;
    } else {
        *y = a.y;
        *x = (a.x + a.width + r.width <= mon.x + mon.width) ? a.x + a.width : a.x - r.width;
    }
    if (*x + r.width > mon.x + mon.width) *x = mon.x + mon.width - r.width;
    if (*x < mon.x) *x = mon.x;
    *push_in = TRUE;
}

/* ---------- plugin ---------- */

static void aggiorna_dimensione(XfcePanelPlugin *p)
{
    GList *c;
    int is = (int)xfce_panel_plugin_get_icon_size(p);
    barra_px = is - 6;
    if (barra_px < 16) barra_px = 16;
    if (barra_px > 32) barra_px = 32;
    for (c = barra_icone; c; c = c->next) ridisegna(c->data);
}

static gboolean dimensione_cambiata(XfcePanelPlugin *p, gint size, gpointer d)
{
    (void)size; (void)d;
    aggiorna_dimensione(p);
    return FALSE;
}

static void orientamento_cambiato(XfcePanelPlugin *p, GtkOrientation o, gpointer d)
{
    (void)o;
    gtk_orientable_set_orientation(GTK_ORIENTABLE(d), xfce_panel_plugin_get_orientation(p));
}

/* I widget del desktop (e i servizi USB/icone) vivono nell'elemento "widget", che gira in un processo
 * a parte: aspetta che il compositore sia pronto (per le ombre), al massimo 6 secondi. */
static int attesa_comp;
static gboolean avvia_widget(gpointer d)
{
    GdkScreen *sc = gdk_screen_get_default();
    if (!gdk_screen_is_composited(sc) && ++attesa_comp < 12) return G_SOURCE_CONTINUE;
    barra_box = GTK_WIDGET(d);
    barra_elemento = GTK_WIDGET(barra_plugin);
    barra_modulo = "widget"; barra_n = 0;
    wid_main(1, NULL);
    barra_modulo = "usb"; barra_n = 0; usb_main(1, NULL);
    barra_modulo = "icone"; barra_n = 0; icone_main(1, NULL);
    return G_SOURCE_REMOVE;
}

static gboolean rivedi_visibilita(gpointer d)
{
    GList *c;
    gboolean qualcuna = FALSE;
    for (c = barra_icone; c; c = c->next) {
        MaginatSI *t = c->data;
        if (t->elemento == GTK_WIDGET(d) && gtk_widget_get_visible(t->evento)) qualcuna = TRUE;
    }
    if (qualcuna) gtk_widget_show(GTK_WIDGET(d)); else gtk_widget_hide(GTK_WIDGET(d));
    return G_SOURCE_REMOVE;
}

static void costruisci(XfcePanelPlugin *plugin)
{
    const char *nome = xfce_panel_plugin_get_name(plugin);
    GtkWidget *box;
    barra_plugin = plugin;
    barra_elemento = GTK_WIDGET(plugin);
    box = gtk_box_new(xfce_panel_plugin_get_orientation(plugin), 0);
    barra_box = box;
    gtk_container_add(GTK_CONTAINER(plugin), box);
    gtk_widget_show(box);
    xfce_panel_plugin_set_small(plugin, TRUE);
    g_signal_connect(plugin, "size-changed", G_CALLBACK(dimensione_cambiata), NULL);
    g_signal_connect(plugin, "orientation-changed", G_CALLBACK(orientamento_cambiato), box);
    aggiorna_dimensione(plugin);
    barra_n = 0;
    if (nome && !strcmp(nome, "maginat-volume")) { barra_modulo = "volume"; vol_main(1, NULL); }
    else if (nome && !strcmp(nome, "maginat-luminosita")) { barra_modulo = "luminosita"; lum_main(1, NULL); }
    else if (nome && !strcmp(nome, "maginat-bluetooth")) { barra_modulo = "bluetooth"; bt_main(1, NULL); }
    else if (nome && !strcmp(nome, "maginat-batteria")) { barra_modulo = "batteria"; batt_main(1, NULL); }
    else if (nome && !strcmp(nome, "maginat-rete")) { barra_modulo = "rete"; rete_main(1, NULL); }
    else if (nome && !strcmp(nome, "maginat-stampante")) { barra_modulo = "stampante"; stamp_main(1, NULL); }
    else if (nome && !strcmp(nome, "maginat-widget")) g_timeout_add(500, avvia_widget, box);
    else g_warning("maginat-barra: elemento sconosciuto '%s'", nome ? nome : "?");
    /* senza icone visibili (niente Bluetooth, niente batteria...) l'elemento non occupa spazio nel pannello.
     * Il pannello mostra l'elemento appena costruito, quindi si ricontrolla subito dopo. */
    g_idle_add(rivedi_visibilita, plugin);
}

XFCE_PANEL_PLUGIN_REGISTER(costruisci);
