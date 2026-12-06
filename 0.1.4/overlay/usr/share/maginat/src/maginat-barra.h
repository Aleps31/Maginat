/* maginat-barra.h: al posto di GtkStatusIcon, le icone di stato vanno nel plugin "Maginat indicatori" del pannello,
 * dove si possono trascinare e riordinare. Incluso con -include nei moduli (volume, luminosita, Bluetooth, batteria, widget).
 * Licenza: GPL-2.0-or-later
 */
#ifndef MAGINAT_BARRA_H
#define MAGINAT_BARRA_H
#include <gtk/gtk.h>

typedef struct _MaginatSI MaginatSI;
MaginatSI *maginat_si_new(void);
void maginat_si_set_from_pixbuf(MaginatSI *s, GdkPixbuf *pb);
void maginat_si_set_from_icon_name(MaginatSI *s, const gchar *nome);
void maginat_si_set_tooltip_text(MaginatSI *s, const gchar *testo);
void maginat_si_set_visible(MaginatSI *s, gboolean v);
gboolean maginat_si_get_visible(MaginatSI *s);
gboolean maginat_si_get_geometry(MaginatSI *s, GdkScreen **sc, GdkRectangle *a, GtkOrientation *o);
void maginat_si_position_menu(GtkMenu *m, gint *x, gint *y, gboolean *push_in, gpointer dati);

#define GtkStatusIcon MaginatSI
#define gtk_status_icon_new maginat_si_new
#define gtk_status_icon_set_from_pixbuf maginat_si_set_from_pixbuf
#define gtk_status_icon_set_from_icon_name maginat_si_set_from_icon_name
#define gtk_status_icon_set_tooltip_text maginat_si_set_tooltip_text
#define gtk_status_icon_set_visible maginat_si_set_visible
#define gtk_status_icon_get_visible maginat_si_get_visible
#define gtk_status_icon_get_geometry maginat_si_get_geometry
#define gtk_status_icon_position_menu maginat_si_position_menu
#endif
