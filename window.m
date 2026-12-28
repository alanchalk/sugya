// The כוותא built-in: one window whose contents the program paints itself.
// macOS only. The launcher links this file only into programs that use it.
//
// Everything is drawn into a bitmap, which is copied to the window once per
// frame. With SUGYA_WINDOW_SCRIPT set there is no window: events come from the
// script, one per frame. Commands are separated by semicolons:
//   click X Y   move X Y   type TEXT   delete   save PATH
// The window closes at the end of the script.
#import <Cocoa/Cocoa.h>
#import <CoreText/CoreText.h>
#import <QuartzCore/QuartzCore.h>

#if !__has_feature(objc_arc)
#error Compile with -fobjc-arc
#endif

typedef struct Value Value;
extern void sugya_release(Value *v);
extern Value *sugya_copy(const char *s);
// Text starts after the 16-byte header described in runtime.c.
static const char *text_of(Value *v) { return (const char*)v+16; }

static void fail(const char *message) {
    fprintf(stderr,"קשיא: %s\n",message);
    exit(1);
}

@interface SugyaDelegate: NSObject <NSWindowDelegate> @end

static CGContextRef canvas;
static NSWindow *window;
static SugyaDelegate *delegate;
static NSMutableArray<NSString*> *script;
static CGFloat height;
static BOOL started,closed,settle;
// Input of the current frame. A click counts when the button is released, and
// only for a widget in which it was also pressed.
static CGPoint mouse,pressed;
static BOOL down,went_down,went_up;
static NSMutableString *typed;
static BOOL focused;
static CGPoint focus;

@implementation SugyaDelegate
- (BOOL)windowShouldClose:(NSWindow*)sender { closed=YES; return NO; }
@end

static void need_window(void) { if(!canvas) fail("יש לקרוא תחילה לכוותא.התחל"); }
static void set_color(CGFloat r,CGFloat g,CGFloat b) {
    CGContextSetRGBFillColor(canvas,r/255,g/255,b/255,1);
}
static void clear(void) {
    CGContextSaveGState(canvas);
    set_color(255,255,255);
    CGContextFillRect(canvas,CGRectMake(0,0,100000,100000));
    CGContextRestoreGState(canvas);
    set_color(0,0,0);
}

long long sugya_window_open(Value *title,long long w,long long h) {
    @autoreleasepool {
        if(canvas) fail("כוותא כבר נפתחה");
        if(w<1 || h<1 || w>10000 || h>10000) fail("מידות כוותא לא חוקיות");
        height=h;
        typed=[NSMutableString new];
        mouse=pressed=CGPointMake(-1,-1);
        const char *commands=getenv("SUGYA_WINDOW_SCRIPT");
        CGFloat scale=1;
        if(commands) {
            script=[NSMutableArray new];
            for(NSString *part in [@(commands) componentsSeparatedByString:@";"]) {
                NSString *command=[part stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
                if(command.length) [script addObject:command];
            }
        } else {
            [NSApplication sharedApplication];
            [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
            [NSApp finishLaunching];
            window=[[NSWindow alloc] initWithContentRect:NSMakeRect(0,0,w,h)
                styleMask:NSWindowStyleMaskTitled|NSWindowStyleMaskClosable|NSWindowStyleMaskMiniaturizable
                backing:NSBackingStoreBuffered defer:NO];
            window.releasedWhenClosed=NO;
            window.title=@(text_of(title)) ?: @"";
            window.acceptsMouseMovedEvents=YES;
            delegate=[SugyaDelegate new];
            window.delegate=delegate;
            window.contentView.wantsLayer=YES;
            [window center];
            [window makeKeyAndOrderFront:nil];
            [NSApp activateIgnoringOtherApps:YES];
            scale=window.backingScaleFactor;
            window.contentView.layer.contentsScale=scale;
        }
        CGColorSpaceRef space=CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
        canvas=CGBitmapContextCreate(NULL,(size_t)(w*scale),(size_t)(h*scale),8,0,space,
            (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
        CGColorSpaceRelease(space);
        if(!canvas) fail("אין די זיכרון");
        // Positions are measured from the top left corner.
        CGContextTranslateCTM(canvas,0,h*scale);
        CGContextScaleCTM(canvas,scale,-scale);
        clear();
    }
    sugya_release(title);
    return 0;
}

static void press(CGPoint p) { mouse=pressed=p; down=went_down=YES; focused=NO; }
static void release_button(CGPoint p) { mouse=p; down=NO; went_up=YES; }
static void save(NSString *path) {
    CGImageRef image=CGBitmapContextCreateImage(canvas);
    NSBitmapImageRep *rep=[[NSBitmapImageRep alloc] initWithCGImage:image];
    NSData *png=[rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
    if(![png writeToFile:path atomically:YES]) fail("אין לשמור את התמונה");
    CGImageRelease(image);
}

// Take one event from the script. Returns NO at its end.
static BOOL scripted_event(void) {
    while(script.count) {
        NSString *command=script[0];
        [script removeObjectAtIndex:0];
        double x=0,y=0;
        if([command hasPrefix:@"save "]) { save([command substringFromIndex:5]); continue; }
        if([command hasPrefix:@"type "]) [typed appendString:[command substringFromIndex:5]];
        else if([command isEqual:@"delete"]) [typed appendString:@"\x7f"];
        else if(sscanf(command.UTF8String,"click %lf %lf",&x,&y)==2) {
            press(CGPointMake(x,y));
            [script insertObject:[NSString stringWithFormat:@"release %f %f",x,y] atIndex:0];
        }
        else if(sscanf(command.UTF8String,"release %lf %lf",&x,&y)==2) release_button(CGPointMake(x,y));
        else if(sscanf(command.UTF8String,"move %lf %lf",&x,&y)==2) mouse=CGPointMake(x,y);
        else fail("פקודה לא מוכרת ב־SUGYA_WINDOW_SCRIPT");
        return YES;
    }
    return NO;
}

// Wait for an event that can change what the program draws.
static void window_event(void) {
    while(!closed) @autoreleasepool {
        NSEvent *event=[NSApp nextEventMatchingMask:NSEventMaskAny untilDate:NSDate.distantFuture
            inMode:NSDefaultRunLoopMode dequeue:YES];
        NSEventType type=event.type;
        if(type==NSEventTypeKeyDown) {
            NSString *keys=event.characters;
            if(event.modifierFlags&NSEventModifierFlagCommand) {
                NSString *key=event.charactersIgnoringModifiers.lowercaseString;
                // Key codes also work while a Hebrew layout is active.
                if([key isEqual:@"q"] || [key isEqual:@"w"] || event.keyCode==12 || event.keyCode==13) closed=YES;
                continue;
            }
            [typed appendString:keys ?: @""];
            return;
        }
        CGPoint p=event.locationInWindow;
        p.y=height-p.y;
        BOOL ours=event.window==window;
        [NSApp sendEvent:event];
        if(!ours) continue;
        if(type==NSEventTypeLeftMouseDown) { press(p); return; }
        if(type==NSEventTypeLeftMouseUp) { release_button(p); return; }
        if(type==NSEventTypeMouseMoved || type==NSEventTypeLeftMouseDragged) { mouse=p; return; }
    }
}

// Show the finished frame, wait for input and begin the next frame. Returns 0
// once the window is closed.
long long sugya_window_active(void) {
    need_window();
    @autoreleasepool {
        BOOL first=!started;
        started=YES;
        if(!first && window) {
            CGImageRef image=CGBitmapContextCreateImage(canvas);
            [CATransaction begin];
            [CATransaction setDisableActions:YES];
            window.contentView.layer.contents=(__bridge id)image;
            [CATransaction commit];
            CGImageRelease(image);
        }
        went_down=went_up=NO;
        [typed setString:@""];
        // After input, draw once more without waiting, since a widget may have
        // changed something that was drawn before it.
        if(first || settle) settle=NO;
        else {
            if(script) closed=!scripted_event();
            else window_event();
            settle=YES;
        }
        if(closed) { [window orderOut:nil]; return 0; }
        clear();
    }
    return 1;
}

long long sugya_window_color(long long r,long long g,long long b) {
    need_window();
    if(r<0 || g<0 || b<0 || r>255 || g>255 || b>255) fail("ערכי צבע הם מ־0 עד 255");
    set_color(r,g,b);
    return 0;
}
long long sugya_window_rectangle(long long x,long long y,long long w,long long h) {
    need_window();
    CGContextFillRect(canvas,CGRectMake(x,y,w,h));
    return 0;
}

// The first letter decides the direction of the whole line.
static BOOL right_to_left(NSString *s) {
    for(NSUInteger i=0;i<s.length;++i) {
        unichar c=[s characterAtIndex:i];
        if((c>=0x590 && c<=0x8FF) || (c>=0xFB1D && c<=0xFEFC)) return YES;
        if([NSCharacterSet.letterCharacterSet characterIsMember:c]) return NO;
    }
    return NO;
}
static CTLineRef new_line(NSString *s,CGFloat size) {
    if(size<1 || size>1000) fail("גודל אות לא חוקי");
    CTFontRef font=CTFontCreateUIFontForLanguage(kCTFontUIFontSystem,size,NULL);
    CTWritingDirection direction=right_to_left(s)?kCTWritingDirectionRightToLeft:kCTWritingDirectionLeftToRight;
    CTParagraphStyleSetting setting={kCTParagraphStyleSpecifierBaseWritingDirection,sizeof direction,&direction};
    CTParagraphStyleRef style=CTParagraphStyleCreate(&setting,1);
    NSDictionary *attributes=@{
        (id)kCTFontAttributeName:(__bridge id)font,
        (id)kCTParagraphStyleAttributeName:(__bridge id)style,
        (id)kCTForegroundColorFromContextAttributeName:@YES};
    CFAttributedStringRef text=CFAttributedStringCreate(NULL,(__bridge CFStringRef)s,(__bridge CFDictionaryRef)attributes);
    CTLineRef line=CTLineCreateWithAttributedString(text);
    CFRelease(text); CFRelease(style); CFRelease(font);
    return line;
}
static CGFloat width_of(NSString *s,CGFloat size) {
    CTLineRef line=new_line(s,size);
    CGFloat width=CTLineGetTypographicBounds(line,NULL,NULL,NULL);
    CFRelease(line);
    return width;
}
// Draw with the top left corner of the line at x, y.
static void draw_text(NSString *s,CGFloat x,CGFloat y,CGFloat size) {
    CTLineRef line=new_line(s,size);
    CGFloat ascent;
    CTLineGetTypographicBounds(line,&ascent,NULL,NULL);
    CGContextSetTextMatrix(canvas,CGAffineTransformMakeScale(1,-1));
    CGContextSetTextPosition(canvas,x,y+ascent);
    CTLineDraw(line,canvas);
    CFRelease(line);
}
static CGFloat line_height(CGFloat size) {
    CGFloat ascent,descent;
    CTLineRef line=new_line(@"א",size);
    CTLineGetTypographicBounds(line,&ascent,&descent,NULL);
    CFRelease(line);
    return ascent+descent;
}
// Text given to the runtime is consumed.
static NSString *take_text(Value *v) {
    NSString *s=@(text_of(v)) ?: @"";
    sugya_release(v);
    return s;
}

long long sugya_window_write(Value *text,long long x,long long y,long long size) {
    need_window();
    @autoreleasepool { draw_text(take_text(text),x,y,size); }
    return 0;
}
long long sugya_window_width(Value *text,long long size) {
    @autoreleasepool { return (long long)ceil(width_of(take_text(text),size)); }
}
long long sugya_window_mouse_x(void) { need_window(); return (long long)floor(mouse.x); }
long long sugya_window_mouse_y(void) { need_window(); return (long long)floor(mouse.y); }

static BOOL clicked(CGRect r) {
    return went_up && CGRectContainsPoint(r,mouse) && CGRectContainsPoint(r,pressed);
}
// Whether the area was clicked during this frame, for widgets written in Sugya.
long long sugya_window_clicked(long long x,long long y,long long w,long long h) {
    need_window();
    return clicked(CGRectMake(x,y,w,h));
}

static void fill_round(CGRect r,CGFloat radius) {
    radius=MIN(radius,MIN(r.size.width,r.size.height)/2);
    CGPathRef path=CGPathCreateWithRoundedRect(r,radius,radius,NULL);
    CGContextAddPath(canvas,path);
    CGContextFillPath(canvas);
    CGPathRelease(path);
}
static void check_size(long long w,long long h) { if(w<1 || h<1) fail("מידות רכיב לא חוקיות"); }

// Widgets leave the current color unchanged.
long long sugya_window_button(Value *label,long long x,long long y,long long w,long long h) {
    need_window();
    check_size(w,h);
    CGRect r=CGRectMake(x,y,w,h);
    @autoreleasepool {
        NSString *s=take_text(label);
        BOOL over=CGRectContainsPoint(r,mouse), held=down && over && CGRectContainsPoint(r,pressed);
        CGFloat size=MAX(1,MIN(16,h*0.5));
        CGContextSaveGState(canvas);
        if(held) set_color(24,72,160);
        else if(over) set_color(62,124,226);
        else set_color(41,103,205);
        fill_round(r,7);
        CGContextClipToRect(canvas,r);
        set_color(255,255,255);
        draw_text(s,x+(w-width_of(s,size))/2,y+(h-line_height(size))/2,size);
        CGContextRestoreGState(canvas);
    }
    return clicked(r);
}

// A one-line text field. Give it the current text, and store the text it returns.
// A field is recognized between frames by its position.
Value *sugya_window_field(Value *value,long long x,long long y,long long w,long long h) {
    need_window();
    check_size(w,h);
    CGRect r=CGRectMake(x,y,w,h);
    Value *result;
    @autoreleasepool {
        NSMutableString *s=[take_text(value) mutableCopy];
        if(went_down && CGRectContainsPoint(r,mouse)) { focused=YES; focus=r.origin; }
        BOOL active=focused && CGPointEqualToPoint(focus,r.origin);
        if(active) for(NSUInteger i=0;i<typed.length;++i) {
            unichar c=[typed characterAtIndex:i];
            if(c==0x7f || c==8) {
                if(s.length) [s deleteCharactersInRange:[s rangeOfComposedCharacterSequenceAtIndex:s.length-1]];
            } else if(c>=32 && !(c>=0xF700 && c<=0xF8FF)) [s appendFormat:@"%C",c];
        }
        CGFloat size=MAX(1,MIN(16,h*0.5)),pad=8,width=width_of(s,size),line=line_height(size);
        BOOL rtl=!s.length || right_to_left(s);
        // Align to the start of the line, unless the end would be hidden.
        BOOL right=rtl==(width<=w-2*pad);
        CGFloat left=right?x+w-pad-width:x+pad;
        CGContextSaveGState(canvas);
        if(active) set_color(41,103,205); else set_color(170,176,186);
        fill_round(r,6);
        set_color(255,255,255);
        CGFloat border=active?2:1;
        if(w>2*border && h>2*border) fill_round(CGRectInset(r,border,border),5);
        CGContextClipToRect(canvas,CGRectInset(r,MIN(3,w/2.0),0));
        set_color(20,24,32);
        draw_text(s,left,y+(h-line)/2,size);
        if(active) CGContextFillRect(canvas,CGRectMake(rtl?left-2:left+width+1,y+(h-line)/2,1.5,line));
        CGContextRestoreGState(canvas);
        result=sugya_copy(s.UTF8String ?: "");
    }
    return result;
}
