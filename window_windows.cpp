// The Windows backend of window.c: Win32 for the window and its input, GDI+ for
// shapes and images, and Uniscribe for text, since GDI+ cannot say where each
// character of right-to-left text is.
#ifndef UNICODE
#define UNICODE
#endif
#define NOMINMAX
#include <windows.h>
#include <windowsx.h>
#include <objidl.h>
#include <algorithm>
namespace Gdiplus { using std::min; using std::max; }
#include <gdiplus.h>
#include <usp10.h>
#include <cmath>
#include <map>
#include <memory>
#include <string>
#include <vector>
#include <cstdlib>
#include <cstring>
#include "window.h"

static HWND window;
static HDC canvas;
static HBITMAP bitmap;
static int canvas_width,canvas_height;
static int min_width,min_height;
static double scale=1; // pixels of the screen for one unit of the program

static std::wstring wide(const char *s) {
    int n=MultiByteToWideChar(CP_UTF8,0,s,-1,nullptr,0);
    std::wstring result(n>0?n:1,L'\0');
    if(n>0) MultiByteToWideChar(CP_UTF8,0,s,-1,&result[0],n);
    result.resize(result.size()-1);
    return result;
}
static std::string narrow(const wchar_t *s,int count) {
    int n=WideCharToMultiByte(CP_UTF8,0,s,count,nullptr,0,nullptr,nullptr);
    std::string result(n,'\0');
    if(n) WideCharToMultiByte(CP_UTF8,0,s,count,&result[0],n,nullptr,nullptr);
    return result;
}
static void report(int type,double x=0,double y=0,int key=0,int mods=0,const std::string& text="") {
    Event e;
    std::memset(&e,0,sizeof e);
    e.type=type; e.x=x; e.y=y; e.key=key; e.mods=mods;
    text.copy(e.text,sizeof e.text-1);
    ui_event(&e);
}

// ---- Input ----

static int key_of(WPARAM code) {
    switch(code) {
        case VK_LEFT: return KEY_LEFT;
        case VK_RIGHT: return KEY_RIGHT;
        case VK_UP: return KEY_UP;
        case VK_DOWN: return KEY_DOWN;
        case VK_HOME: return KEY_HOME;
        case VK_END: return KEY_END;
        case VK_RETURN: return KEY_ENTER;
        case VK_ESCAPE: return KEY_ESCAPE;
        case VK_TAB: return KEY_TAB;
        case VK_BACK: return KEY_BACKSPACE;
        case VK_DELETE: return KEY_DELETE;
        case VK_SPACE: return ' ';
    }
    // Virtual keys are Latin letters in a Hebrew layout too.
    if(code>='A' && code<='Z') return (int)code-'A'+'a';
    if(code>='0' && code<='9') return (int)code;
    if(code>=VK_NUMPAD0 && code<=VK_NUMPAD9) return (int)(code-VK_NUMPAD0)+'0';
    return 0;
}
static bool is_down(int key) { return GetKeyState(key)<0; }
static SIZE outer(int w,int h) {
    RECT r={0,0,(LONG)std::ceil(w*scale),(LONG)std::ceil(h*scale)};
    AdjustWindowRect(&r,(DWORD)GetWindowLongPtrW(window,GWL_STYLE),FALSE);
    SIZE size={r.right-r.left,r.bottom-r.top};
    return size;
}
static LRESULT CALLBACK procedure(HWND hwnd,UINT message,WPARAM w,LPARAM l) {
    static wchar_t high;
    double x=GET_X_LPARAM(l)/scale,y=GET_Y_LPARAM(l)/scale;
    switch(message) {
        case WM_CLOSE: report(EVENT_CLOSE); return 0;
        case WM_LBUTTONDOWN: SetCapture(hwnd); report(EVENT_DOWN,x,y); return 0;
        case WM_LBUTTONUP: ReleaseCapture(); report(EVENT_UP,x,y); return 0;
        case WM_MOUSEMOVE: report(EVENT_MOVE,x,y); return 0;
        case WM_MOUSEWHEEL: report(EVENT_WHEEL,0,-GET_WHEEL_DELTA_WPARAM(w)*60.0/WHEEL_DELTA); return 0;
        case WM_KILLFOCUS: report(EVENT_BLUR); return 0;
        case WM_KEYDOWN: {
            // Control with Alt types characters in some layouts.
            bool control=is_down(VK_CONTROL) && !is_down(VK_MENU);
            int key=key_of(w);
            if(control && (key=='q' || key=='w')) { report(EVENT_CLOSE); return 0; }
            report(EVENT_KEY,0,0,key,(control?WITH_COMMAND|WITH_WORD:0)|(is_down(VK_SHIFT)?WITH_SHIFT:0));
            return 0;
        }
        case WM_KEYUP: report(EVENT_KEY_UP,0,0,key_of(w)); return 0;
        case WM_CHAR: {
            wchar_t c=(wchar_t)w;
            if(c>=0xD800 && c<0xDC00) { high=c; return 0; }
            if(c>=0xDC00 && c<0xE000) {
                wchar_t pair[]={high,c};
                if(high) report(EVENT_TEXT,0,0,0,0,narrow(pair,2));
                high=0;
            } else if(c>=32 && c!=127) report(EVENT_TEXT,0,0,0,0,narrow(&c,1));
            return 0;
        }
        case WM_SIZE:
            if(w!=SIZE_MINIMIZED && window)
                report(EVENT_RESIZE,std::floor(LOWORD(l)/scale),std::floor(HIWORD(l)/scale));
            return 0;
        case WM_GETMINMAXINFO:
            if(window && min_width) {
                SIZE size=outer(min_width,min_height);
                auto info=reinterpret_cast<MINMAXINFO*>(l);
                info->ptMinTrackSize.x=size.cx;
                info->ptMinTrackSize.y=size.cy;
            }
            return 0;
        case WM_ERASEBKGND: return 1;
        case WM_PAINT: {
            PAINTSTRUCT paint;
            HDC dc=BeginPaint(hwnd,&paint);
            RECT all;
            GetClientRect(hwnd,&all);
            int cw=(int)std::ceil(canvas_width*scale),ch=(int)std::ceil(canvas_height*scale);
            if(canvas) BitBlt(dc,0,0,cw,ch,canvas,0,0,SRCCOPY);
            // The window may already be larger than the last frame.
            RECT right={cw,0,all.right,all.bottom},bottom={0,ch,all.right,all.bottom};
            FillRect(dc,&right,(HBRUSH)GetStockObject(WHITE_BRUSH));
            FillRect(dc,&bottom,(HBRUSH)GetStockObject(WHITE_BRUSH));
            EndPaint(hwnd,&paint);
            return 0;
        }
    }
    return DefWindowProcW(hwnd,message,w,l);
}

static void start_drawing() {
    static ULONG_PTR token;
    if(token) return;
    Gdiplus::GdiplusStartupInput input;
    if(Gdiplus::GdiplusStartup(&token,&input,nullptr)!=Gdiplus::Ok) sugya_fail("אין לצייר במערכת הזאת");
}
void ui_open(const char *title,int w,int h,int visible) {
    start_drawing();
    if(!visible) return;
    SetProcessDPIAware();
    HDC screen=GetDC(nullptr);
    scale=GetDeviceCaps(screen,LOGPIXELSX)/96.0;
    ReleaseDC(nullptr,screen);
    WNDCLASSW type={};
    type.lpfnWndProc=procedure;
    type.hInstance=GetModuleHandleW(nullptr);
    type.hCursor=LoadCursorW(nullptr,MAKEINTRESOURCEW(32512)); // the arrow
    type.hIcon=LoadIconW(nullptr,MAKEINTRESOURCEW(32512));
    type.lpszClassName=L"Sugya";
    RegisterClassW(&type);
    DWORD style=WS_OVERLAPPED|WS_CAPTION|WS_SYSMENU|WS_MINIMIZEBOX;
    HWND created=CreateWindowExW(0,L"Sugya",wide(title).c_str(),style,CW_USEDEFAULT,CW_USEDEFAULT,
        100,100,nullptr,nullptr,type.hInstance,nullptr);
    if(!created) sugya_fail("אין מסך לפתוח בו כוותא");
    window=created;
    SIZE size=outer(w,h);
    SetWindowPos(window,nullptr,0,0,size.cx,size.cy,SWP_NOMOVE|SWP_NOZORDER);
    ShowWindow(window,SW_SHOW);
    SetForegroundWindow(window);
}
void ui_close(void) { DestroyWindow(window); window=nullptr; }
void ui_resizable(int w,int h) {
    min_width=w; min_height=h;
    LONG_PTR style=GetWindowLongPtrW(window,GWL_STYLE),flexible=style|WS_THICKFRAME|WS_MAXIMIZEBOX;
    if(style==flexible) return;
    SetWindowLongPtrW(window,GWL_STYLE,flexible);
    SIZE size=outer(canvas_width,canvas_height);
    SetWindowPos(window,nullptr,0,0,size.cx,size.cy,SWP_NOMOVE|SWP_NOZORDER|SWP_FRAMECHANGED);
}
void ui_wait(double seconds) {
    MSG message;
    if(seconds!=0) MsgWaitForMultipleObjectsEx(0,nullptr,seconds<0?INFINITE:(DWORD)std::ceil(seconds*1000),
        QS_ALLINPUT,MWMO_INPUTAVAILABLE);
    while(PeekMessageW(&message,nullptr,0,0,PM_REMOVE)) {
        TranslateMessage(&message);
        DispatchMessageW(&message);
    }
}
char *ui_paste(void) {
    char *result=nullptr;
    if(!OpenClipboard(window)) return nullptr;
    if(HANDLE data=GetClipboardData(CF_UNICODETEXT)) if(auto s=static_cast<const wchar_t*>(GlobalLock(data))) {
        std::string text=narrow(s,(int)std::wcslen(s));
        result=static_cast<char*>(std::malloc(text.size()+1));
        if(result) std::memcpy(result,text.c_str(),text.size()+1);
        GlobalUnlock(data);
    }
    CloseClipboard();
    return result;
}
void ui_copy(const char *s) {
    // Other programs expect Windows line endings.
    std::wstring text;
    for(wchar_t c:wide(s)) { if(c==L'\n') text+=L'\r'; text+=c; }
    size_t bytes=(text.size()+1)*sizeof(wchar_t);
    if(!OpenClipboard(window)) return;
    EmptyClipboard();
    if(HGLOBAL data=GlobalAlloc(GMEM_MOVEABLE,bytes)) {
        std::memcpy(GlobalLock(data),text.c_str(),bytes);
        GlobalUnlock(data);
        if(!SetClipboardData(CF_UNICODETEXT,data)) GlobalFree(data);
    }
    CloseClipboard();
}

// ---- Drawing ----

void ui_begin(int w,int h) {
    if(!canvas || w!=canvas_width || h!=canvas_height) {
        if(canvas) { DeleteDC(canvas); DeleteObject(bitmap); }
        BITMAPINFO info={};
        info.bmiHeader.biSize=sizeof info.bmiHeader;
        info.bmiHeader.biWidth=(LONG)std::ceil(w*scale);
        info.bmiHeader.biHeight=-(LONG)std::ceil(h*scale);
        info.bmiHeader.biPlanes=1;
        info.bmiHeader.biBitCount=32;
        void *bits;
        canvas=CreateCompatibleDC(nullptr);
        bitmap=CreateDIBSection(canvas,&info,DIB_RGB_COLORS,&bits,nullptr,0);
        if(!canvas || !bitmap) sugya_fail("אין די זיכרון");
        SelectObject(canvas,bitmap);
        SetBkMode(canvas,TRANSPARENT);
        canvas_width=w; canvas_height=h;
    }
    Area all={0,0,(double)w+1,(double)h+1};
    ui_fill(all,0,0xFFFFFF);
}
void ui_show(void) { InvalidateRect(window,nullptr,FALSE); UpdateWindow(window); }
void ui_save(const char *path) {
    const CLSID png={0x557CF406,0x1A04,0x11D3,{0x9A,0x73,0x00,0x00,0xF8,0x1E,0xF3,0x2E}};
    GdiFlush();
    Gdiplus::Bitmap image(bitmap,nullptr);
    if(image.Save(wide(path).c_str(),&png,nullptr)!=Gdiplus::Ok) sugya_fail("אין לשמור את התמונה");
}
static Gdiplus::Color solid(unsigned c) { return Gdiplus::Color(255,(BYTE)(c>>16),(BYTE)(c>>8),(BYTE)c); }
// Text is drawn by GDI on the same canvas, so GDI+ is used for one shape at a time.
struct Painter {
    Gdiplus::Graphics g;
    Painter(): g(canvas) {
        g.SetPageUnit(Gdiplus::UnitPixel);
        g.ScaleTransform((Gdiplus::REAL)scale,(Gdiplus::REAL)scale);
        g.SetSmoothingMode(Gdiplus::SmoothingModeAntiAlias);
        // Pixels are measured from their corner, as in the other systems.
        g.SetPixelOffsetMode(Gdiplus::PixelOffsetModeHalf);
    }
};
static Gdiplus::RectF gdi(Area r) {
    return Gdiplus::RectF((Gdiplus::REAL)r.x,(Gdiplus::REAL)r.y,(Gdiplus::REAL)r.w,(Gdiplus::REAL)r.h);
}
void ui_fill(Area r,double radius,unsigned color) {
    Painter painter;
    Gdiplus::SolidBrush brush(solid(color));
    if(r.w<=0 || r.h<=0) return;
    radius=std::min(radius,std::min(r.w,r.h)/2);
    if(radius<=0) { painter.g.FillRectangle(&brush,gdi(r)); return; }
    Gdiplus::GraphicsPath path;
    auto corner=[&](double x,double y,int angle) {
        Area box={x,y,2*radius,2*radius};
        path.AddArc(gdi(box),(Gdiplus::REAL)angle,90);
    };
    corner(r.x,r.y,180);
    corner(r.x+r.w-2*radius,r.y,270);
    corner(r.x+r.w-2*radius,r.y+r.h-2*radius,0);
    corner(r.x,r.y+r.h-2*radius,90);
    path.CloseFigure();
    painter.g.FillPath(&brush,&path);
}
void ui_stroke(double x1,double y1,double x2,double y2,double width,unsigned color) {
    Painter painter;
    Gdiplus::Pen pen(solid(color),(Gdiplus::REAL)width);
    pen.SetStartCap(Gdiplus::LineCapRound);
    pen.SetEndCap(Gdiplus::LineCapRound);
    painter.g.DrawLine(&pen,(Gdiplus::REAL)x1,(Gdiplus::REAL)y1,(Gdiplus::REAL)x2,(Gdiplus::REAL)y2);
}
void ui_clip(Area r) {
    SaveDC(canvas);
    IntersectClipRect(canvas,(int)std::floor(r.x*scale),(int)std::floor(r.y*scale),
        (int)std::ceil((r.x+r.w)*scale),(int)std::ceil((r.y+r.h)*scale));
}
void ui_unclip(void) { RestoreDC(canvas,-1); }

static Gdiplus::Bitmap *image_at(const char *path) {
    // Never freed, since GDI+ may already be gone when the program ends.
    static auto& images=*new std::map<std::string,Gdiplus::Bitmap*>;
    auto found=images.find(path);
    if(found!=images.end()) return found->second;
    auto image=new Gdiplus::Bitmap(wide(path).c_str());
    if(image->GetLastStatus()!=Gdiplus::Ok) { delete image; image=nullptr; }
    return images[path]=image;
}
int ui_image_size(const char *path,double *w,double *h) {
    auto image=image_at(path);
    if(!image) return 0;
    *w=image->GetWidth();
    *h=image->GetHeight();
    return 1;
}
void ui_image(const char *path,Area r) {
    Painter painter;
    auto image=image_at(path);
    painter.g.SetInterpolationMode(Gdiplus::InterpolationModeHighQualityBicubic);
    // Without this, the edges mix with the background.
    Gdiplus::ImageAttributes edges;
    edges.SetWrapMode(Gdiplus::WrapModeTileFlipXY);
    painter.g.DrawImage(image,gdi(r),0,0,(Gdiplus::REAL)image->GetWidth(),
        (Gdiplus::REAL)image->GetHeight(),Gdiplus::UnitPixel,&edges);
}

static HFONT font_of(double size) {
    static auto& fonts=*new std::map<int,HFONT>;
    int pixels=std::max(1,(int)std::lround(size*scale));
    HFONT& font=fonts[pixels];
    if(!font) font=CreateFontW(-pixels,0,0,0,FW_NORMAL,FALSE,FALSE,FALSE,DEFAULT_CHARSET,OUT_DEFAULT_PRECIS,
        CLIP_DEFAULT_PRECIS,ANTIALIASED_QUALITY,DEFAULT_PITCH|FF_DONTCARE,L"Segoe UI");
    return font;
}
// One line of text, analyzed by Uniscribe.
struct Text {
    SCRIPT_STRING_ANALYSIS analysis=nullptr;
    HGDIOBJ previous;
    Text(const std::wstring& s,int rtl,double size) {
        previous=SelectObject(canvas,font_of(size));
        if(s.empty()) return;
        SCRIPT_CONTROL control={};
        SCRIPT_STATE state={};
        state.uBidiLevel=rtl?1:0;
        HRESULT result=ScriptStringAnalyse(canvas,s.c_str(),(int)s.size(),(int)s.size()*3/2+16,-1,
            SSA_GLYPHS|SSA_FALLBACK|(rtl?SSA_RTL:0),0,&control,&state,nullptr,nullptr,nullptr,&analysis);
        if(FAILED(result)) analysis=nullptr;
    }
    ~Text() {
        if(analysis) ScriptStringFree(&analysis);
        SelectObject(canvas,previous);
    }
    Text(const Text&)=delete;
};
double ui_line_height(double size) {
    TEXTMETRICW metrics;
    HGDIOBJ previous=SelectObject(canvas,font_of(size));
    GetTextMetricsW(canvas,&metrics);
    SelectObject(canvas,previous);
    return metrics.tmHeight/scale;
}
double ui_width(const char *s,int rtl,double size) {
    Text text(wide(s),rtl,size);
    const SIZE *extent=text.analysis?ScriptString_pSize(text.analysis):nullptr;
    return extent?extent->cx/scale:0;
}
void ui_text(const char *s,int rtl,double x,double y,double size,unsigned color) {
    Text text(wide(s),rtl,size);
    SetTextColor(canvas,RGB(color>>16,color>>8&255,color&255));
    if(text.analysis) ScriptStringOut(text.analysis,(int)std::lround(x*scale),(int)std::lround(y*scale),0,nullptr,0,0,FALSE);
}
void ui_characters(const char *s,int rtl,double size,double *lead,double *trail) {
    std::wstring string=wide(s);
    Text text(string,rtl,size);
    int unit=0;
    for(size_t i=0;s[i];) {
        size_t n=1;
        while(((unsigned char)s[i+n]&0xC0)==0x80) ++n;
        int a=0,b=0;
        if(text.analysis && unit<(int)string.size()) {
            ScriptStringCPtoX(text.analysis,unit,FALSE,&a);
            ScriptStringCPtoX(text.analysis,unit+(n==4?1:0),TRUE,&b);
        }
        lead[i]=a/scale;
        trail[i]=b/scale;
        unit+=n==4?2:1;
        i+=n;
    }
}
