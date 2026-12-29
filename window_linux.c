// The Linux backend of window.c: GTK 3 for the window and its input, Cairo for
// drawing and Pango for text. A script needs only the last two, so it also runs
// without a display.
#include <gtk/gtk.h>
#include <math.h>
#include <stdlib.h>
#include <string.h>
#include "window.h"

static GtkWidget *window,*view;
static GtkIMContext *method;
static cairo_surface_t *surface;
static cairo_t *canvas;
static int canvas_width,canvas_height,canvas_scale;

static void report(int type,double x,double y,int key,int mods,const char *text) {
    Event e;
    memset(&e,0,sizeof e);
    e.type=type; e.x=x; e.y=y; e.key=key; e.mods=mods;
    if(text) g_strlcpy(e.text,text,sizeof e.text);
    ui_event(&e);
}

// ---- Input ----

static int key_of(const GdkEventKey *event) {
    switch(event->keyval) {
        case GDK_KEY_Left: case GDK_KEY_KP_Left: return KEY_LEFT;
        case GDK_KEY_Right: case GDK_KEY_KP_Right: return KEY_RIGHT;
        case GDK_KEY_Up: case GDK_KEY_KP_Up: return KEY_UP;
        case GDK_KEY_Down: case GDK_KEY_KP_Down: return KEY_DOWN;
        case GDK_KEY_Home: case GDK_KEY_KP_Home: return KEY_HOME;
        case GDK_KEY_End: case GDK_KEY_KP_End: return KEY_END;
        case GDK_KEY_Return: case GDK_KEY_KP_Enter: return KEY_ENTER;
        case GDK_KEY_Escape: return KEY_ESCAPE;
        case GDK_KEY_Tab: case GDK_KEY_ISO_Left_Tab: return KEY_TAB;
        case GDK_KEY_BackSpace: return KEY_BACKSPACE;
        case GDK_KEY_Delete: case GDK_KEY_KP_Delete: return KEY_DELETE;
        case GDK_KEY_space: return ' ';
    }
    guint c=gdk_keyval_to_lower(event->keyval);
    if((c>='a' && c<='z') || (c>='0' && c<='9')) return (int)c;
    // In a Hebrew layout, look for a Latin letter on the same key.
    GdkKeymapKey *keys;
    guint *values;
    gint count;
    int found=0;
    GdkKeymap *map=gdk_keymap_get_for_display(gdk_display_get_default());
    if(gdk_keymap_get_entries_for_keycode(map,event->hardware_keycode,&keys,&values,&count)) {
        for(gint i=0;i<count && !found;++i)
            if((values[i]>='a' && values[i]<='z') || (values[i]>='0' && values[i]<='9')) found=(int)values[i];
        g_free(keys);
        g_free(values);
    }
    return found;
}
static gboolean on_key(GtkWidget *w,GdkEventKey *event,gpointer data) {
    (void)w; (void)data;
    int key=key_of(event);
    if(event->type==GDK_KEY_RELEASE) {
        gtk_im_context_filter_keypress(method,event);
        report(EVENT_KEY_UP,0,0,key,0,NULL);
        return TRUE;
    }
    // Control with Alt types characters in some layouts.
    int control=(event->state&GDK_CONTROL_MASK) && !(event->state&GDK_MOD1_MASK);
    int mods=(control?WITH_COMMAND|WITH_WORD:0)|(event->state&GDK_SHIFT_MASK?WITH_SHIFT:0);
    if(control && (key=='q' || key=='w')) { report(EVENT_CLOSE,0,0,0,0,NULL); return TRUE; }
    report(EVENT_KEY,0,0,key,mods,NULL);
    if(!control) gtk_im_context_filter_keypress(method,event);
    return TRUE;
}
static void on_text(GtkIMContext *context,const char *s,gpointer data) {
    (void)context; (void)data;
    // An input method may commit more than one event can hold.
    while(*s) {
        char part[64];
        g_utf8_strncpy(part,s,8);
        if((unsigned char)*part>=32 && *part!=127) report(EVENT_TEXT,0,0,0,0,part);
        s+=strlen(part);
    }
}
static gboolean on_button(GtkWidget *w,GdkEventButton *event,gpointer data) {
    (void)w; (void)data;
    // Double clicks also arrive as two single ones.
    if(event->button!=1) return TRUE;
    if(event->type==GDK_BUTTON_PRESS) report(EVENT_DOWN,event->x,event->y,0,0,NULL);
    if(event->type==GDK_BUTTON_RELEASE) report(EVENT_UP,event->x,event->y,0,0,NULL);
    return TRUE;
}
static gboolean on_motion(GtkWidget *w,GdkEventMotion *event,gpointer data) {
    (void)w; (void)data;
    report(EVENT_MOVE,event->x,event->y,0,0,NULL);
    return TRUE;
}
static gboolean on_scroll(GtkWidget *w,GdkEventScroll *event,gpointer data) {
    (void)w; (void)data;
    double x=0,y=0;
    if(event->direction==GDK_SCROLL_UP) y=-1;
    else if(event->direction==GDK_SCROLL_DOWN) y=1;
    else if(event->direction==GDK_SCROLL_SMOOTH) gdk_event_get_scroll_deltas((GdkEvent*)event,&x,&y);
    if(y) report(EVENT_WHEEL,0,y*50,0,0,NULL);
    return TRUE;
}
static gboolean on_focus(GtkWidget *w,GdkEventFocus *event,gpointer data) {
    (void)w; (void)data;
    if(event->in) gtk_im_context_focus_in(method);
    else { gtk_im_context_focus_out(method); report(EVENT_BLUR,0,0,0,0,NULL); }
    return FALSE;
}
static gboolean on_close(GtkWidget *w,GdkEvent *event,gpointer data) {
    (void)w; (void)event; (void)data;
    report(EVENT_CLOSE,0,0,0,0,NULL);
    return TRUE;
}
static void on_size(GtkWidget *w,GdkRectangle *size,gpointer data) {
    (void)w; (void)data;
    if(size->width!=canvas_width || size->height!=canvas_height)
        report(EVENT_RESIZE,size->width,size->height,0,0,NULL);
}
static gboolean on_draw(GtkWidget *w,cairo_t *c,gpointer data) {
    (void)w; (void)data;
    cairo_set_source_rgb(c,1,1,1);
    cairo_paint(c);
    if(surface) { cairo_set_source_surface(c,surface,0,0); cairo_paint(c); }
    return TRUE;
}

void ui_open(const char *title,int w,int h,int visible) {
    if(!visible) return;
    // The canvas has its own colors, and positions always count from the left.
    if(!gtk_init_check(NULL,NULL)) sugya_fail("אין מסך לפתוח בו כוותא");
    window=gtk_window_new(GTK_WINDOW_TOPLEVEL);
    gtk_window_set_title(GTK_WINDOW(window),title);
    gtk_window_set_resizable(GTK_WINDOW(window),FALSE);
    view=gtk_drawing_area_new();
    gtk_widget_set_size_request(view,w,h);
    gtk_widget_set_can_focus(view,TRUE);
    gtk_widget_add_events(view,GDK_BUTTON_PRESS_MASK|GDK_BUTTON_RELEASE_MASK|GDK_POINTER_MOTION_MASK|
        GDK_SCROLL_MASK|GDK_SMOOTH_SCROLL_MASK|GDK_KEY_PRESS_MASK|GDK_KEY_RELEASE_MASK|GDK_FOCUS_CHANGE_MASK);
    gtk_container_add(GTK_CONTAINER(window),view);
    method=gtk_im_multicontext_new();
    gtk_im_context_set_use_preedit(method,FALSE);
    g_signal_connect(method,"commit",G_CALLBACK(on_text),NULL);
    g_signal_connect(window,"delete-event",G_CALLBACK(on_close),NULL);
    g_signal_connect(view,"key-press-event",G_CALLBACK(on_key),NULL);
    g_signal_connect(view,"key-release-event",G_CALLBACK(on_key),NULL);
    g_signal_connect(view,"button-press-event",G_CALLBACK(on_button),NULL);
    g_signal_connect(view,"button-release-event",G_CALLBACK(on_button),NULL);
    g_signal_connect(view,"motion-notify-event",G_CALLBACK(on_motion),NULL);
    g_signal_connect(view,"scroll-event",G_CALLBACK(on_scroll),NULL);
    g_signal_connect(view,"focus-in-event",G_CALLBACK(on_focus),NULL);
    g_signal_connect(view,"focus-out-event",G_CALLBACK(on_focus),NULL);
    g_signal_connect(view,"size-allocate",G_CALLBACK(on_size),NULL);
    g_signal_connect(view,"draw",G_CALLBACK(on_draw),NULL);
    canvas_width=w; canvas_height=h;
    gtk_widget_show_all(window);
    gtk_im_context_set_client_window(method,gtk_widget_get_window(view));
    gtk_widget_grab_focus(view);
}
void ui_close(void) {
    gtk_widget_destroy(window);
    window=NULL;
    while(gtk_events_pending()) gtk_main_iteration();
}
void ui_resizable(int w,int h) {
    // The size so far becomes the first size, not the smallest.
    if(!gtk_window_get_resizable(GTK_WINDOW(window)))
        gtk_window_set_default_size(GTK_WINDOW(window),canvas_width,canvas_height);
    gtk_widget_set_size_request(view,w,h);
    gtk_window_set_resizable(GTK_WINDOW(window),TRUE);
}
static gboolean on_timeout(gpointer fired) { *(int*)fired=1; return G_SOURCE_REMOVE; }
void ui_wait(double seconds) {
    if(seconds!=0) {
        int fired=0;
        guint timer=seconds>0?g_timeout_add((guint)ceil(seconds*1000),on_timeout,&fired):0;
        gtk_main_iteration();
        if(timer && !fired) g_source_remove(timer);
    }
    while(gtk_events_pending()) gtk_main_iteration();
}
char *ui_paste(void) {
    // Memory from GLib comes from malloc.
    return gtk_clipboard_wait_for_text(gtk_clipboard_get(GDK_SELECTION_CLIPBOARD));
}
void ui_copy(const char *s) {
    GtkClipboard *clipboard=gtk_clipboard_get(GDK_SELECTION_CLIPBOARD);
    gtk_clipboard_set_text(clipboard,s,-1);
    gtk_clipboard_store(clipboard);
}

// ---- Drawing ----

void ui_begin(int w,int h) {
    int scale=window?gtk_widget_get_scale_factor(view):1;
    if(!canvas || w!=canvas_width || h!=canvas_height || scale!=canvas_scale) {
        if(canvas) { cairo_destroy(canvas); cairo_surface_destroy(surface); }
        surface=cairo_image_surface_create(CAIRO_FORMAT_ARGB32,w*scale,h*scale);
        cairo_surface_set_device_scale(surface,scale,scale);
        canvas=cairo_create(surface);
        if(cairo_status(canvas)) sugya_fail("אין די זיכרון");
        canvas_width=w; canvas_height=h; canvas_scale=scale;
    }
    Area all={0,0,w,h};
    ui_fill(all,0,0xFFFFFF);
}
void ui_show(void) {
    cairo_surface_flush(surface);
    gtk_widget_queue_draw(view);
}
void ui_save(const char *path) {
    if(cairo_surface_write_to_png(surface,path)) sugya_fail("אין לשמור את התמונה");
}
static void set_color(unsigned c) {
    cairo_set_source_rgb(canvas,(c>>16)/255.0,(c>>8&255)/255.0,(c&255)/255.0);
}
void ui_fill(Area r,double radius,unsigned color) {
    set_color(color);
    radius=MIN(radius,MIN(r.w,r.h)/2);
    cairo_new_path(canvas);
    if(radius<=0) cairo_rectangle(canvas,r.x,r.y,r.w,r.h);
    else {
        cairo_arc(canvas,r.x+r.w-radius,r.y+radius,radius,-G_PI/2,0);
        cairo_arc(canvas,r.x+r.w-radius,r.y+r.h-radius,radius,0,G_PI/2);
        cairo_arc(canvas,r.x+radius,r.y+r.h-radius,radius,G_PI/2,G_PI);
        cairo_arc(canvas,r.x+radius,r.y+radius,radius,G_PI,3*G_PI/2);
        cairo_close_path(canvas);
    }
    cairo_fill(canvas);
}
void ui_stroke(double x1,double y1,double x2,double y2,double width,unsigned color) {
    set_color(color);
    cairo_new_path(canvas);
    cairo_set_line_width(canvas,width);
    cairo_set_line_cap(canvas,CAIRO_LINE_CAP_ROUND);
    cairo_move_to(canvas,x1,y1);
    cairo_line_to(canvas,x2,y2);
    cairo_stroke(canvas);
}
void ui_clip(Area r) {
    cairo_save(canvas);
    cairo_new_path(canvas);
    cairo_rectangle(canvas,r.x,r.y,r.w,r.h);
    cairo_clip(canvas);
}
void ui_unclip(void) { cairo_restore(canvas); }

static GdkPixbuf *image_at(const char *path) {
    static GHashTable *images;
    gpointer image;
    if(!images) images=g_hash_table_new(g_str_hash,g_str_equal);
    if(!g_hash_table_lookup_extended(images,path,NULL,&image)) {
        image=gdk_pixbuf_new_from_file(path,NULL);
        g_hash_table_insert(images,g_strdup(path),image);
    }
    return image;
}
int ui_image_size(const char *path,double *w,double *h) {
    GdkPixbuf *image=image_at(path);
    if(!image) return 0;
    *w=gdk_pixbuf_get_width(image);
    *h=gdk_pixbuf_get_height(image);
    return 1;
}
void ui_image(const char *path,Area r) {
    GdkPixbuf *image=image_at(path);
    cairo_save(canvas);
    cairo_translate(canvas,r.x,r.y);
    cairo_scale(canvas,r.w/gdk_pixbuf_get_width(image),r.h/gdk_pixbuf_get_height(image));
    gdk_cairo_set_source_pixbuf(canvas,image,0,0);
    cairo_pattern_set_extend(cairo_get_source(canvas),CAIRO_EXTEND_PAD);
    cairo_rectangle(canvas,0,0,gdk_pixbuf_get_width(image),gdk_pixbuf_get_height(image));
    cairo_fill(canvas);
    cairo_restore(canvas);
}

static PangoLayout *new_layout(const char *s,int rtl,double size) {
    PangoLayout *layout=pango_cairo_create_layout(canvas);
    PangoContext *context=pango_layout_get_context(layout);
    PangoFontDescription *font=pango_font_description_from_string("Sans");
    pango_font_description_set_absolute_size(font,size*PANGO_SCALE);
    pango_layout_set_font_description(layout,font);
    pango_font_description_free(font);
    pango_context_set_base_dir(context,rtl?PANGO_DIRECTION_RTL:PANGO_DIRECTION_LTR);
    pango_layout_context_changed(layout);
    pango_layout_set_auto_dir(layout,FALSE);
    pango_layout_set_single_paragraph_mode(layout,TRUE);
    // Without a width, the start of the line is always at its left edge.
    pango_layout_set_alignment(layout,rtl?PANGO_ALIGN_RIGHT:PANGO_ALIGN_LEFT);
    pango_layout_set_text(layout,s,-1);
    return layout;
}
static void extents(PangoLayout *layout,double *w,double *h) {
    PangoRectangle r;
    pango_layout_get_extents(layout,NULL,&r);
    *w=(double)r.width/PANGO_SCALE;
    *h=(double)r.height/PANGO_SCALE;
}
double ui_line_height(double size) {
    double w,h;
    PangoLayout *layout=new_layout("א",1,size);
    extents(layout,&w,&h);
    g_object_unref(layout);
    return h;
}
double ui_width(const char *s,int rtl,double size) {
    double w,h;
    PangoLayout *layout=new_layout(s,rtl,size);
    extents(layout,&w,&h);
    g_object_unref(layout);
    return w;
}
void ui_text(const char *s,int rtl,double x,double y,double size,unsigned color) {
    PangoLayout *layout=new_layout(s,rtl,size);
    set_color(color);
    cairo_move_to(canvas,x,y);
    pango_cairo_show_layout(canvas,layout);
    g_object_unref(layout);
}
void ui_characters(const char *s,int rtl,double size,double *lead,double *trail) {
    PangoLayout *layout=new_layout(s,rtl,size);
    for(const char *p=s;*p;p=g_utf8_next_char(p)) {
        PangoRectangle r;
        pango_layout_index_to_pos(layout,(int)(p-s),&r);
        // The width of a right-to-left character is negative.
        lead[p-s]=(double)r.x/PANGO_SCALE;
        trail[p-s]=(double)(r.x+r.width)/PANGO_SCALE;
    }
    g_object_unref(layout);
}
