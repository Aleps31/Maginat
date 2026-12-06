/* Maginat - Copyright (C) 2026 Alessandro Pisanu ("Aleps31") - GPL-2.0-or-later
 * Libreria di avvio per nm-applet (LD_PRELOAD): tiene nascosta la sua icona nell'area di notifica.
 * nm-applet continua a lavorare (password, VPN, notifiche); l'icona visibile e' quella di maginat-rete. */
#define _GNU_SOURCE
#include <gtk/gtk.h>
#include <dlfcn.h>

typedef void (*fn_vis)(GtkStatusIcon *, gboolean);

static void nascondi(GtkStatusIcon *i)
{
    static fn_vis reale;
    if (!reale) reale = (fn_vis)dlsym(RTLD_NEXT, "gtk_status_icon_set_visible");
    if (i && reale) reale(i, FALSE);
}

GtkStatusIcon *gtk_status_icon_new(void)
{
    static GtkStatusIcon *(*reale)(void);
    GtkStatusIcon *i;
    if (!reale) reale = dlsym(RTLD_NEXT, "gtk_status_icon_new");
    i = reale();
    nascondi(i);
    return i;
}

GtkStatusIcon *gtk_status_icon_new_from_icon_name(const gchar *nome)
{
    static GtkStatusIcon *(*reale)(const gchar *);
    GtkStatusIcon *i;
    if (!reale) reale = dlsym(RTLD_NEXT, "gtk_status_icon_new_from_icon_name");
    i = reale(nome);
    nascondi(i);
    return i;
}

GtkStatusIcon *gtk_status_icon_new_from_pixbuf(GdkPixbuf *pb)
{
    static GtkStatusIcon *(*reale)(GdkPixbuf *);
    GtkStatusIcon *i;
    if (!reale) reale = dlsym(RTLD_NEXT, "gtk_status_icon_new_from_pixbuf");
    i = reale(pb);
    nascondi(i);
    return i;
}

void gtk_status_icon_set_visible(GtkStatusIcon *i, gboolean v)
{
    (void)v;
    nascondi(i);
}
