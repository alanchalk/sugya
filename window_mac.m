// The macOS backend of window.c: Cocoa, Core Graphics and Core Text.
// Everything is drawn into a bitmap, which is copied to the window once per frame.
#import <Cocoa/Cocoa.h>
#import <CoreText/CoreText.h>
#import <QuartzCore/QuartzCore.h>
#include "window.h"

#if !__has_feature(objc_arc)
#error Compile with -fobjc-arc
#endif

@interface SugyaDelegate: NSObject <NSWindowDelegate> @end

static CGContextRef canvas;
static NSWindow *window;
static SugyaDelegate *delegate;
static CGFloat canvas_scale;
static int canvas_width,canvas_height;

static void report(int type,CGPoint p,int key,int mods,const char *text) {
    Event e;
    memset(&e,0,sizeof e);
    e.type=type; e.x=p.x; e.y=p.y; e.key=key; e.mods=mods;
    if(text) strlcpy(e.text,text,sizeof e.text);
    ui_event(&e);
}

@implementation SugyaDelegate
- (BOOL)windowShouldClose:(NSWindow*)sender { report(EVENT_CLOSE,CGPointZero,0,0,NULL); return NO; }
- (void)windowDidResignKey:(NSNotification*)note { report(EVENT_BLUR,CGPointZero,0,0,NULL); }
- (void)windowDidResize:(NSNotification*)note {
    NSSize size=window.contentView.frame.size;
    report(EVENT_RESIZE,CGPointMake(size.width,size.height),0,0,NULL);
}
- (void)windowDidChangeBackingProperties:(NSNotification*)note { [self windowDidResize:note]; }
@end

void ui_open(const char *title,int w,int h,int visible) { @autoreleasepool {
    if(!visible) return;
    [NSApplication sharedApplication];
    [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
    [NSApp finishLaunching];
    window=[[NSWindow alloc] initWithContentRect:NSMakeRect(0,0,w,h)
        styleMask:NSWindowStyleMaskTitled|NSWindowStyleMaskClosable|NSWindowStyleMaskMiniaturizable
        backing:NSBackingStoreBuffered defer:NO];
    window.releasedWhenClosed=NO;
    window.title=@(title) ?: @"";
    window.acceptsMouseMovedEvents=YES;
    // The canvas is always white, so the title bar should match it.
    window.appearance=[NSAppearance appearanceNamed:NSAppearanceNameAqua];
    window.contentView.wantsLayer=YES;
    window.contentView.layer.contentsGravity=kCAGravityTopLeft;
    window.contentView.layer.backgroundColor=NSColor.whiteColor.CGColor;
    delegate=[SugyaDelegate new];
    window.delegate=delegate;
    [window center];
    [window makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
}}
void ui_close(void) { [window orderOut:nil]; }
void ui_resizable(int w,int h) {
    window.styleMask|=NSWindowStyleMaskResizable;
    window.contentMinSize=NSMakeSize(w,h);
}

void ui_begin(int w,int h) {
    CGFloat scale=window?window.backingScaleFactor:1;
    if(!canvas || w!=canvas_width || h!=canvas_height || scale!=canvas_scale) {
        if(canvas) CGContextRelease(canvas);
        CGColorSpaceRef space=CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
        canvas=CGBitmapContextCreate(NULL,(size_t)(w*scale),(size_t)(h*scale),8,0,space,
            (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
        CGColorSpaceRelease(space);
        if(!canvas) sugya_fail("אין די זיכרון");
        canvas_width=w; canvas_height=h; canvas_scale=scale;
        // Positions are measured from the top left corner.
        CGContextTranslateCTM(canvas,0,h*scale);
        CGContextScaleCTM(canvas,scale,-scale);
    }
    Area all={0,0,w,h};
    ui_fill(all,0,0xFFFFFF);
}
void ui_show(void) { @autoreleasepool {
    CGImageRef image=CGBitmapContextCreateImage(canvas);
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    window.contentView.layer.contentsScale=canvas_scale;
    window.contentView.layer.contents=(__bridge id)image;
    [CATransaction commit];
    CGImageRelease(image);
}}
void ui_save(const char *path) { @autoreleasepool {
    CGImageRef image=CGBitmapContextCreateImage(canvas);
    NSBitmapImageRep *rep=[[NSBitmapImageRep alloc] initWithCGImage:image];
    NSData *png=[rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
    CGImageRelease(image);
    if(![png writeToFile:@(path) atomically:YES]) sugya_fail("אין לשמור את התמונה");
}}

// ---- Input ----

static int key_of(NSEvent *event) {
    switch(event.keyCode) {
        case 123: return KEY_LEFT;
        case 124: return KEY_RIGHT;
        case 125: return KEY_DOWN;
        case 126: return KEY_UP;
        case 115: return KEY_HOME;
        case 119: return KEY_END;
        case 36: case 76: return KEY_ENTER;
        case 53: return KEY_ESCAPE;
        case 48: return KEY_TAB;
        case 51: return KEY_BACKSPACE;
        case 117: return KEY_DELETE;
        case 49: return ' ';
    }
    NSString *s=event.charactersIgnoringModifiers.lowercaseString;
    if(s.length) {
        unichar c=[s characterAtIndex:0];
        if((c>='a' && c<='z') || (c>='0' && c<='9')) return c;
    }
    // In a Hebrew layout, use the letter that is printed on the same key.
    static const char ansi[]="asdfhgzxcv\0bqweryt123465\0" "97\0" "80\0ou\0ip\0lj\0k\0\0\0\0nm";
    return event.keyCode<sizeof ansi-1?ansi[event.keyCode]:0;
}
static int mods_of(NSEvent *event) {
    NSEventModifierFlags f=event.modifierFlags;
    return (f&NSEventModifierFlagCommand?WITH_COMMAND:0)|(f&NSEventModifierFlagShift?WITH_SHIFT:0)|
        (f&NSEventModifierFlagOption?WITH_WORD:0);
}
static void handle(NSEvent *event) {
    NSEventType type=event.type;
    if(type==NSEventTypeKeyDown) {
        int key=key_of(event),mods=mods_of(event);
        if(mods&WITH_COMMAND && (key=='q' || key=='w')) { report(EVENT_CLOSE,CGPointZero,0,0,NULL); return; }
        report(EVENT_KEY,CGPointZero,key,mods,NULL);
        NSString *s=event.characters;
        unichar c=s.length?[s characterAtIndex:0]:0;
        // Function keys arrive as private characters.
        if(!(mods&WITH_COMMAND) && c>=32 && c!=0x7f && !(c>=0xF700 && c<=0xF8FF))
            report(EVENT_TEXT,CGPointZero,0,mods,s.UTF8String);
        return;
    }
    if(type==NSEventTypeKeyUp) { report(EVENT_KEY_UP,CGPointZero,key_of(event),0,NULL); return; }
    // macOS does not report other keys released while Command is down.
    if(type==NSEventTypeFlagsChanged && !(event.modifierFlags&NSEventModifierFlagCommand) &&
        (event.keyCode==54 || event.keyCode==55)) report(EVENT_BLUR,CGPointZero,0,0,NULL);
    CGPoint p=event.locationInWindow;
    BOOL ours=event.window==window;
    CGFloat h=window.contentView.frame.size.height;
    p.y=h-p.y;
    [NSApp sendEvent:event];
    if(!ours) return;
    if(type==NSEventTypeLeftMouseDown) {
        // The title bar and the edges belong to the system.
        if(p.x>=0 && p.y>=0 && p.x<window.contentView.frame.size.width && p.y<h) report(EVENT_DOWN,p,0,0,NULL);
    }
    else if(type==NSEventTypeLeftMouseUp) report(EVENT_UP,p,0,0,NULL);
    else if(type==NSEventTypeMouseMoved || type==NSEventTypeLeftMouseDragged) report(EVENT_MOVE,p,0,0,NULL);
    else if(type==NSEventTypeScrollWheel) {
        CGFloat y=-event.scrollingDeltaY*(event.hasPreciseScrollingDeltas?1:20);
        if(y) report(EVENT_WHEEL,CGPointMake(0,y),0,0,NULL);
    }
}
void ui_wait(double seconds) { @autoreleasepool {
    NSDate *until=seconds<0?NSDate.distantFuture:[NSDate dateWithTimeIntervalSinceNow:seconds];
    for(;;) {
        NSEvent *event=[NSApp nextEventMatchingMask:NSEventMaskAny untilDate:until
            inMode:NSDefaultRunLoopMode dequeue:YES];
        if(!event) return;
        handle(event);
        until=NSDate.distantPast; // and whatever else has arrived
    }
}}
char *ui_paste(void) { @autoreleasepool {
    const char *s=[NSPasteboard.generalPasteboard stringForType:NSPasteboardTypeString].UTF8String;
    return s?strdup(s):NULL;
}}
void ui_copy(const char *s) { @autoreleasepool {
    [NSPasteboard.generalPasteboard clearContents];
    [NSPasteboard.generalPasteboard setString:@(s) ?: @"" forType:NSPasteboardTypeString];
}}

// ---- Drawing ----

static CGRect cg(Area r) { return CGRectMake(r.x,r.y,r.w,r.h); }
static void set_color(unsigned c) {
    CGContextSetRGBFillColor(canvas,(c>>16)/255.0,(c>>8&255)/255.0,(c&255)/255.0,1);
    CGContextSetRGBStrokeColor(canvas,(c>>16)/255.0,(c>>8&255)/255.0,(c&255)/255.0,1);
}
void ui_fill(Area r,double radius,unsigned color) {
    set_color(color);
    radius=MIN(radius,MIN(r.w,r.h)/2);
    if(radius<=0) { CGContextFillRect(canvas,cg(r)); return; }
    CGPathRef path=CGPathCreateWithRoundedRect(cg(r),radius,radius,NULL);
    CGContextAddPath(canvas,path);
    CGContextFillPath(canvas);
    CGPathRelease(path);
}
void ui_stroke(double x1,double y1,double x2,double y2,double width,unsigned color) {
    set_color(color);
    CGContextSetLineWidth(canvas,width);
    CGContextSetLineCap(canvas,kCGLineCapRound);
    CGContextMoveToPoint(canvas,x1,y1);
    CGContextAddLineToPoint(canvas,x2,y2);
    CGContextStrokePath(canvas);
}
void ui_clip(Area r) { CGContextSaveGState(canvas); CGContextClipToRect(canvas,cg(r)); }
void ui_unclip(void) { CGContextRestoreGState(canvas); }

static CGImageRef image_at(const char *path) {
    static NSMutableDictionary *images;
    if(!images) images=[NSMutableDictionary new];
    NSString *key=@(path);
    if(!key) return NULL;
    if(!images[key]) {
        NSURL *url=[NSURL fileURLWithPath:key];
        CGImageSourceRef source=CGImageSourceCreateWithURL((__bridge CFURLRef)url,NULL);
        CGImageRef image=source?CGImageSourceCreateImageAtIndex(source,0,NULL):NULL;
        if(source) CFRelease(source);
        images[key]=image?(__bridge_transfer id)image:(id)NSNull.null;
    }
    return images[key]==NSNull.null?NULL:(__bridge CGImageRef)images[key];
}
int ui_image_size(const char *path,double *w,double *h) { @autoreleasepool {
    CGImageRef image=image_at(path);
    if(!image) return 0;
    *w=CGImageGetWidth(image);
    *h=CGImageGetHeight(image);
    return 1;
}}
void ui_image(const char *path,Area r) { @autoreleasepool {
    CGContextSaveGState(canvas);
    CGContextSetInterpolationQuality(canvas,kCGInterpolationHigh);
    CGContextTranslateCTM(canvas,r.x,r.y+r.h);
    CGContextScaleCTM(canvas,1,-1);
    CGContextDrawImage(canvas,CGRectMake(0,0,r.w,r.h),image_at(path));
    CGContextRestoreGState(canvas);
}}

static CTLineRef new_line(const char *s,int rtl,double size) {
    CTFontRef font=CTFontCreateUIFontForLanguage(kCTFontUIFontSystem,size,NULL);
    CTWritingDirection direction=rtl?kCTWritingDirectionRightToLeft:kCTWritingDirectionLeftToRight;
    CTParagraphStyleSetting setting={kCTParagraphStyleSpecifierBaseWritingDirection,sizeof direction,&direction};
    CTParagraphStyleRef style=CTParagraphStyleCreate(&setting,1);
    NSDictionary *attributes=@{
        (id)kCTFontAttributeName:(__bridge id)font,
        (id)kCTParagraphStyleAttributeName:(__bridge id)style,
        (id)kCTForegroundColorFromContextAttributeName:@YES};
    CFAttributedStringRef text=CFAttributedStringCreate(NULL,(__bridge CFStringRef)(@(s) ?: @""),
        (__bridge CFDictionaryRef)attributes);
    CTLineRef line=CTLineCreateWithAttributedString(text);
    CFRelease(text); CFRelease(style); CFRelease(font);
    return line;
}
double ui_line_height(double size) { @autoreleasepool {
    CGFloat ascent,descent;
    CTLineRef line=new_line("א",1,size);
    CTLineGetTypographicBounds(line,&ascent,&descent,NULL);
    CFRelease(line);
    return ascent+descent;
}}
double ui_width(const char *s,int rtl,double size) { @autoreleasepool {
    CTLineRef line=new_line(s,rtl,size);
    double width=CTLineGetTypographicBounds(line,NULL,NULL,NULL);
    CFRelease(line);
    return width;
}}
void ui_text(const char *s,int rtl,double x,double y,double size,unsigned color) { @autoreleasepool {
    CTLineRef line=new_line(s,rtl,size);
    CGFloat ascent;
    CTLineGetTypographicBounds(line,&ascent,NULL,NULL);
    set_color(color);
    CGContextSetTextMatrix(canvas,CGAffineTransformMakeScale(1,-1));
    CGContextSetTextPosition(canvas,x,y+ascent);
    CTLineDraw(line,canvas);
    CFRelease(line);
}}
void ui_characters(const char *s,int rtl,double size,double *lead,double *trail) { @autoreleasepool {
    NSString *string=@(s) ?: @"";
    NSUInteger length=string.length;
    double *left=calloc(length+1,sizeof *left),*right=calloc(length+1,sizeof *right);
    char *kind=calloc(length+1,1); // 0 unknown, 1 left to right, 2 right to left
    if(!left || !right || !kind) sugya_fail("אין די זיכרון");
    CTLineRef line=new_line(s,rtl,size);
    for(id item in (__bridge NSArray*)CTLineGetGlyphRuns(line)) {
        CTRunRef run=(__bridge CTRunRef)item;
        BOOL reverse=(CTRunGetStatus(run)&kCTRunStatusRightToLeft)!=0;
        for(CFIndex i=0;i<CTRunGetGlyphCount(run);++i) {
            CFRange one=CFRangeMake(i,1);
            CFIndex at;
            CGPoint p;
            CGSize advance;
            CTRunGetStringIndices(run,one,&at);
            CTRunGetPositions(run,one,&p);
            CTRunGetAdvances(run,one,&advance);
            if(at<0 || at>=(CFIndex)length) continue;
            double a=p.x,b=p.x+advance.width;
            if(!kind[at]) { left[at]=a; right[at]=b; }
            else if(advance.width>0) { left[at]=MIN(left[at],a); right[at]=MAX(right[at],b); }
            kind[at]=reverse?2:1;
        }
    }
    CFRelease(line);
    NSUInteger unit=0;
    double end=rtl?ui_width(s,rtl,size):0;
    for(size_t i=0;s[i] && unit<length;) {
        size_t n=1;
        while(((unsigned char)s[i+n]&0xC0)==0x80) ++n;
        if(kind[unit]) {
            lead[i]=kind[unit]==2?right[unit]:left[unit];
            trail[i]=kind[unit]==2?left[unit]:right[unit];
        } else lead[i]=trail[i]=end; // drawn as part of the character before it
        end=trail[i];
        unit+=n==4?2:1;
        i+=n;
    }
    free(left); free(right); free(kind);
}}
