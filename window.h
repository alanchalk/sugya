// The interface between window.c, which holds everything a program can see, and
// one backend for each system: window_mac.m, window_linux.c or
// window_windows.cpp. A backend only draws, reports input and opens the window.
#ifndef SUGYA_WINDOW_H
#define SUGYA_WINDOW_H
#ifdef __cplusplus
extern "C" {
#endif

typedef struct { double x,y,w,h; } Area; // from the top left corner

enum { EVENT_MOVE, EVENT_DOWN, EVENT_UP, EVENT_WHEEL, EVENT_TEXT, EVENT_KEY,
    EVENT_KEY_UP, EVENT_BLUR, EVENT_RESIZE, EVENT_CLOSE };
// A letter or digit key is its lower-case ASCII code, in any keyboard layout.
enum { KEY_LEFT=128, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_HOME, KEY_END, KEY_ENTER,
    KEY_ESCAPE, KEY_TAB, KEY_BACKSPACE, KEY_DELETE, KEY_COUNT };
// COMMAND is Command on macOS and Control elsewhere. WORD moves by whole words.
// REPEAT is set by window.c when a key stays down.
enum { WITH_COMMAND=1, WITH_SHIFT=2, WITH_WORD=4, WITH_REPEAT=8 };
typedef struct {
    int type;
    double x,y;     // position, new size, or the wheel distance in y
    int key,mods;
    char text[64];  // UTF-8, for EVENT_TEXT
} Event;

// Implemented by window.c.
void ui_event(const Event *e);
void sugya_fail(const char *message);

// Implemented by the backend. Colors are 0xRRGGBB and all text is UTF-8.
// When not visible there is only a canvas, and no display may be needed.
void ui_open(const char *title,int w,int h,int visible);
void ui_close(void);
void ui_resizable(int min_w,int min_h);
void ui_begin(int w,int h);             // a white canvas of this size
void ui_show(void);                     // copy the canvas to the window
void ui_wait(double seconds);           // until an event or the time; forever if negative
void ui_save(const char *path);
void ui_fill(Area r,double radius,unsigned color);
void ui_stroke(double x1,double y1,double x2,double y2,double width,unsigned color);
void ui_clip(Area r);                   // within the clip that is already set
void ui_unclip(void);
int ui_image_size(const char *path,double *w,double *h); // 0 if it cannot be read
void ui_image(const char *path,Area r);
double ui_line_height(double size);
double ui_width(const char *s,int rtl,double size);
void ui_text(const char *s,int rtl,double x,double y,double size,unsigned color);
// The edges where each character begins and ends, from the left of the line. They
// are stored at the byte where the character starts. RTL characters begin at
// their right edge.
void ui_characters(const char *s,int rtl,double size,double *lead,double *trail);
char *ui_paste(void);                   // allocated with malloc, or NULL
void ui_copy(const char *s);

#ifdef __cplusplus
}
#endif
#endif
