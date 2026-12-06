/* Maginat - Copyright (C) 2026 Alessandro Pisanu ("Aleps31") - GPL-2.0-or-later
 * Icona della stampante nella barra: un clic apre "Stampanti" (maginat-stampanti). */
#include <gtk/gtk.h>
#include "maginat-glifi.h"
#include <stdlib.h>

static GtkStatusIcon *icon;
static int is_it(void) { const char *l = getenv("LANG"); return l && l[0] == 'i' && l[1] == 't'; }
static int is_es(void) { const char *l = getenv("LANG"); return l && l[0] == 'e' && l[1] == 's'; }
#define TR(en, it, es) (is_it() ? (it) : (is_es() ? (es) : (en)))

static void apri(GtkStatusIcon *s, gpointer d)
{
    g_spawn_command_line_async("maginat-stampanti", NULL);
}

int main(int argc, char **argv)
{
    GdkPixbuf *pb;
    gtk_init(&argc, &argv);
    icon = gtk_status_icon_new();
    pb = glifo_stampante();
    gtk_status_icon_set_from_pixbuf(icon, pb);
    g_object_unref(pb);
    gtk_status_icon_set_tooltip_text(icon, TR("Printers", "Stampanti", "Impresoras"));
    g_signal_connect(icon, "activate", G_CALLBACK(apri), NULL);
    gtk_status_icon_set_visible(icon, TRUE);
    gtk_main();
    return 0;
}
