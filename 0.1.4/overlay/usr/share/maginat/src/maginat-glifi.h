/* maginat-glifi.h: icone piatte e monocromatiche (stile pannello Xfce / MX Linux) disegnate con cairo.
 * Ogni funzione ritorna un GdkPixbuf quadrato di lato S pixel. Licenza: GPL-2.0-or-later
 */
#ifndef MAGINAT_GLIFI_H
#define MAGINAT_GLIFI_H
#include <gtk/gtk.h>
#include <math.h>

extern int maginat_barra_px __attribute__((weak));
static int glifo_lato(void) { return (&maginat_barra_px && maginat_barra_px >= 12) ? maginat_barra_px : 22; }

/* colore delle icone: scuro per pannello chiaro (predefinito); glifo_tema(1) = chiaro per pannello scuro */
static double gl_col[3] = {0.122, 0.165, 0.216};
static double gl_bordo[3] = {0.96, 0.97, 0.99};
#define GL_R gl_col[0]
#define GL_G gl_col[1]
#define GL_B gl_col[2]
static void glifo_tema(int chiaro)
{
    if (chiaro) { gl_col[0] = 0.90; gl_col[1] = 0.92; gl_col[2] = 0.95; gl_bordo[0] = 0.17; gl_bordo[1] = 0.19; gl_bordo[2] = 0.22; }
    else { gl_col[0] = 0.122; gl_col[1] = 0.165; gl_col[2] = 0.216; gl_bordo[0] = 0.96; gl_bordo[1] = 0.97; gl_bordo[2] = 0.99; }
}

static cairo_t *glifo_nuovo(cairo_surface_t **sf, int S)
{
    cairo_t *c;
    *sf = cairo_image_surface_create(CAIRO_FORMAT_ARGB32, S, S);
    c = cairo_create(*sf);
    cairo_scale(c, S / 24.0, S / 24.0);   /* si disegna su una griglia 24x24 */
    cairo_set_source_rgb(c, GL_R, GL_G, GL_B);
    cairo_set_line_cap(c, CAIRO_LINE_CAP_ROUND);
    cairo_set_line_join(c, CAIRO_LINE_JOIN_ROUND);
    return c;
}

static GdkPixbuf *glifo_fine(cairo_t *c, cairo_surface_t *sf, int S)
{
    GdkPixbuf *pb;
    cairo_destroy(c);
    pb = gdk_pixbuf_get_from_surface(sf, 0, 0, S, S);
    cairo_surface_destroy(sf);
    return pb;
}

static void glifo_rrett(cairo_t *c, double x, double y, double w, double h, double r)
{
    cairo_new_sub_path(c);
    cairo_arc(c, x + w - r, y + r, r, -G_PI / 2, 0);
    cairo_arc(c, x + w - r, y + h - r, r, 0, G_PI / 2);
    cairo_arc(c, x + r, y + h - r, r, G_PI / 2, G_PI);
    cairo_arc(c, x + r, y + r, r, G_PI, 1.5 * G_PI);
    cairo_close_path(c);
}

/* volume: livello 0..100, muto */
static GdkPixbuf *glifo_volume(int v, int muto)
{
    int S = glifo_lato();
    cairo_surface_t *sf;
    cairo_t *c = glifo_nuovo(&sf, S);
    int onde = muto || v <= 0 ? 0 : (v < 34 ? 1 : (v < 67 ? 2 : 3));
    int i;
    /* altoparlante */
    cairo_move_to(c, 3, 9.2);
    cairo_line_to(c, 7.2, 9.2);
    cairo_line_to(c, 12, 4.8);
    cairo_line_to(c, 12, 19.2);
    cairo_line_to(c, 7.2, 14.8);
    cairo_line_to(c, 3, 14.8);
    cairo_close_path(c);
    cairo_fill(c);
    cairo_set_line_width(c, 1.9);
    for (i = 0; i < onde; i++) {
        double r = 4.8 + i * 3.4;
        cairo_new_path(c);
        cairo_arc(c, 11, 12, r, -0.74, 0.74);
        cairo_stroke(c);
    }
    if (muto || v <= 0) {
        cairo_move_to(c, 15.2, 9.4);
        cairo_line_to(c, 20.6, 14.6);
        cairo_move_to(c, 20.6, 9.4);
        cairo_line_to(c, 15.2, 14.6);
        cairo_stroke(c);
    }
    return glifo_fine(c, sf, S);
}

/* luminosita': sole */
static GdkPixbuf *glifo_luminosita(void)
{
    int S = glifo_lato(), i;
    cairo_surface_t *sf;
    cairo_t *c = glifo_nuovo(&sf, S);
    cairo_arc(c, 12, 12, 4.4, 0, 2 * G_PI);
    cairo_fill(c);
    cairo_set_line_width(c, 2.0);
    for (i = 0; i < 8; i++) {
        double a = i * G_PI / 4;
        cairo_move_to(c, 12 + 7.6 * cos(a), 12 + 7.6 * sin(a));
        cairo_line_to(c, 12 + 10.2 * cos(a), 12 + 10.2 * sin(a));
        cairo_stroke(c);
    }
    return glifo_fine(c, sf, S);
}

/* Bluetooth: stato 0 spento, 1 acceso, 2 connesso */
static GdkPixbuf *glifo_bluetooth(int stato)
{
    int S = glifo_lato();
    cairo_surface_t *sf;
    cairo_t *c = glifo_nuovo(&sf, S);
    cairo_set_source_rgba(c, GL_R, GL_G, GL_B, stato == 0 ? 0.45 : 1.0);
    cairo_set_line_width(c, 2.0);
    cairo_move_to(c, 6.4, 7.6);
    cairo_line_to(c, 16.4, 16.4);
    cairo_line_to(c, 11.6, 21);
    cairo_line_to(c, 11.6, 3);
    cairo_line_to(c, 16.4, 7.6);
    cairo_line_to(c, 6.4, 16.4);
    cairo_stroke(c);
    if (stato == 2) {
        cairo_arc(c, 3.6, 12, 1.5, 0, 2 * G_PI);
        cairo_fill(c);
        cairo_arc(c, 20.4, 12, 1.5, 0, 2 * G_PI);
        cairo_fill(c);
    } else if (stato == 0) {
        cairo_set_source_rgba(c, GL_R, GL_G, GL_B, 0.9);
        cairo_set_line_width(c, 2.0);
        cairo_move_to(c, 3.5, 3.5);
        cairo_line_to(c, 20.5, 20.5);
        cairo_stroke(c);
    }
    return glifo_fine(c, sf, S);
}

/* batteria (verticale, come nel pannello MX): pct 0..100, in carica */
static GdkPixbuf *glifo_batteria(int pct, int carica)
{
    int S = glifo_lato();
    cairo_surface_t *sf;
    cairo_t *c = glifo_nuovo(&sf, S);
    double h = 14.0 * pct / 100.0;
    if (pct <= 10 && !carica) cairo_set_source_rgb(c, 0.85, 0.20, 0.20);
    cairo_set_line_width(c, 1.8);
    glifo_rrett(c, 6.6, 5.2, 10.8, 16.6, 2.2);
    cairo_stroke(c);
    glifo_rrett(c, 10, 2.6, 4, 2.4, 0.8);
    cairo_fill(c);
    if (h > 0.5) {
        glifo_rrett(c, 8.5, 20 - (h < 2.5 ? 2.5 : h), 7, h < 2.5 ? 2.5 : h, 0.8);
        cairo_fill(c);
    }
    if (carica) {
        cairo_move_to(c, 13.4, 7.6);
        cairo_line_to(c, 8.6, 14.2);
        cairo_line_to(c, 11.6, 14.2);
        cairo_line_to(c, 10.6, 19.8);
        cairo_line_to(c, 15.6, 12.6);
        cairo_line_to(c, 12.6, 12.6);
        cairo_close_path(c);
        cairo_set_source_rgba(c, gl_bordo[0], gl_bordo[1], gl_bordo[2], 1);
        cairo_set_line_width(c, 2.6);
        cairo_stroke_preserve(c);
        cairo_set_source_rgb(c, GL_R, GL_G, GL_B);
        cairo_fill(c);
    }
    return glifo_fine(c, sf, S);
}

/* stampante: foglio che esce in alto, corpo, foglio in basso */
static GdkPixbuf *glifo_stampante(void)
{
    int S = glifo_lato();
    cairo_surface_t *sf;
    cairo_t *c = glifo_nuovo(&sf, S);
    cairo_set_line_width(c, 1.8);
    glifo_rrett(c, 7, 3, 10, 6, 1.2);          /* foglio in uscita */
    cairo_stroke(c);
    glifo_rrett(c, 3, 8.6, 18, 8.6, 2.4);      /* corpo */
    cairo_stroke(c);
    glifo_rrett(c, 7, 13.6, 10, 7.4, 1.2);     /* foglio in basso */
    cairo_set_source_rgba(c, gl_bordo[0], gl_bordo[1], gl_bordo[2], 1);
    cairo_fill_preserve(c);
    cairo_set_source_rgb(c, GL_R, GL_G, GL_B);
    cairo_stroke(c);
    cairo_arc(c, 17.8, 11.8, 1.0, 0, 2 * G_PI);  /* spia */
    cairo_fill(c);
    cairo_move_to(c, 9.4, 16.6); cairo_line_to(c, 14.6, 16.6);   /* righe di testo */
    cairo_move_to(c, 9.4, 18.6); cairo_line_to(c, 13, 18.6);
    cairo_set_line_width(c, 1.2);
    cairo_stroke(c);
    return glifo_fine(c, sf, S);
}

/* widget del desktop: quattro riquadri */
static GdkPixbuf *glifo_widget(void)
{
    int S = glifo_lato();
    cairo_surface_t *sf;
    cairo_t *c = glifo_nuovo(&sf, S);
    glifo_rrett(c, 3.4, 3.4, 7.6, 9.2, 1.8);
    cairo_fill(c);
    glifo_rrett(c, 13, 3.4, 7.6, 5, 1.8);
    cairo_fill(c);
    glifo_rrett(c, 3.4, 14.6, 7.6, 6, 1.8);
    cairo_fill(c);
    glifo_rrett(c, 13, 10.6, 7.6, 10, 1.8);
    cairo_fill(c);
    return glifo_fine(c, sf, S);
}

/* Wi-Fi (triangolo pieno, come nel pannello MX): livello 0..3, spento = tenue con barra */
static GdkPixbuf *glifo_rete_wifi(int livello, int spento)
{
    int S = glifo_lato(), i;
    cairo_surface_t *sf;
    cairo_t *c = glifo_nuovo(&sf, S);
    double alte[4] = {0, 5.2, 9.8, 14.6};   /* altezza del riempimento dalla punta in su */
    for (i = 0; i < 2; i++) {
        cairo_save(c);
        if (i == 0) {   /* parte spenta (tenue) */
            cairo_set_source_rgba(c, GL_R, GL_G, GL_B, 0.28);
        } else {        /* parte accesa */
            cairo_set_source_rgb(c, GL_R, GL_G, GL_B);
            cairo_rectangle(c, 0, 20.6 - (spento ? 0 : alte[livello < 0 ? 0 : (livello > 3 ? 3 : livello)]), 24, 24);
            cairo_clip(c);
        }
        cairo_move_to(c, 3.6, 6.4);
        cairo_line_to(c, 20.4, 6.4);
        cairo_line_to(c, 12, 20.6);
        cairo_close_path(c);
        cairo_set_line_width(c, 1.6);
        cairo_stroke_preserve(c);
        cairo_fill(c);
        cairo_restore(c);
    }
    if (spento) {
        cairo_set_source_rgba(c, GL_R, GL_G, GL_B, 0.95);
        cairo_set_line_width(c, 2.0);
        cairo_move_to(c, 3.5, 3.5);
        cairo_line_to(c, 20.5, 20.5);
        cairo_stroke(c);
    }
    return glifo_fine(c, sf, S);
}

/* cavo di rete */
static GdkPixbuf *glifo_rete_cavo(int collegato)
{
    int S = glifo_lato();
    cairo_surface_t *sf;
    cairo_t *c = glifo_nuovo(&sf, S);
    cairo_set_source_rgba(c, GL_R, GL_G, GL_B, collegato ? 1.0 : 0.4);
    cairo_set_line_width(c, 1.9);
    glifo_rrett(c, 8, 3.4, 8, 5.4, 1.2);
    cairo_fill(c);
    glifo_rrett(c, 3.4, 14.4, 6, 5, 1.2);
    cairo_fill(c);
    glifo_rrett(c, 14.6, 14.4, 6, 5, 1.2);
    cairo_fill(c);
    cairo_move_to(c, 12, 9); cairo_line_to(c, 12, 12);
    cairo_move_to(c, 6.4, 14.4); cairo_line_to(c, 6.4, 12); cairo_line_to(c, 17.6, 12); cairo_line_to(c, 17.6, 14.4);
    cairo_stroke(c);
    if (!collegato) {
        cairo_set_source_rgba(c, GL_R, GL_G, GL_B, 0.95);
        cairo_move_to(c, 3.5, 3.5); cairo_line_to(c, 20.5, 20.5); cairo_stroke(c);
    }
    return glifo_fine(c, sf, S);
}

/* notifiche: campana, con puntino se ci sono notifiche nuove */
static GdkPixbuf *glifo_campana(int nuove)
{
    int S = glifo_lato();
    cairo_surface_t *sf;
    cairo_t *c = glifo_nuovo(&sf, S);
    cairo_move_to(c, 5.4, 17);
    cairo_curve_to(c, 7, 15.5, 7, 13, 7, 10.4);
    cairo_curve_to(c, 7, 7.4, 9, 5.6, 12, 5.6);
    cairo_curve_to(c, 15, 5.6, 17, 7.4, 17, 10.4);
    cairo_curve_to(c, 17, 13, 17, 15.5, 18.6, 17);
    cairo_close_path(c);
    cairo_fill(c);
    cairo_arc(c, 12, 4.4, 1.5, 0, 2 * G_PI);
    cairo_fill(c);
    cairo_arc(c, 12, 19.6, 2.1, 0, G_PI);
    cairo_fill(c);
    if (nuove) {
        cairo_set_source_rgb(c, 0.85, 0.15, 0.15);
        cairo_arc(c, 18.2, 6.2, 3.2, 0, 2 * G_PI);
        cairo_fill(c);
    }
    return glifo_fine(c, sf, S);
}
#endif
