#include <stdio.h>
#include <stdlib.h>
#include <errno.h>
#include <ctype.h>
#include <string.h>
#include <stddef.h>

// Text is UTF-8. A Windows console needs to be told, and is restored at exit.
#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
static UINT previous_page;
static void restore_console(void) {
    fflush(stdout);
    SetConsoleOutputCP(previous_page);
}
static void utf8_console(void) {
    static int ready;
    if(ready) return;
    ready=1;
    previous_page=GetConsoleOutputCP();
    if(previous_page && SetConsoleOutputCP(CP_UTF8)) atexit(restore_console);
}
#else
static void utf8_console(void) {}
#endif

void sugya_div_error(void) {
    utf8_console();
    fputs("קשיא: חלוקה באפס או גלישה בחלוקה\n", stderr);
    exit(1);
}

long long sugya_read(void) {
    char buf[256], *end;
    fflush(stdout);
    if (fgets(buf,sizeof buf,stdin) && (strchr(buf,'\n') || feof(stdin))) {
        errno=0;
        long long n=strtoll(buf,&end,10);
        if (!errno && end!=buf) {
            while (isspace((unsigned char)*end)) ++end;
            if (!*end) return n;
        }
    }
    utf8_console();
    fputs("קשיא: נדרש מספר שלם\n",stderr);
    exit(1);
}

#include <stdint.h>
// Both strings and objects start with a reference count and a field mask.
// fields[1] keeps the layout portable to MSVC's C compiler.
typedef struct { size_t refs,mask; intptr_t fields[1]; } Value;
enum { VALUE_HEADER=offsetof(Value,fields) };
static Value *alloc_value(size_t bytes,size_t mask) {
    if(bytes>SIZE_MAX-VALUE_HEADER) abort();
    Value *v=calloc(1,VALUE_HEADER+bytes);
    if(!v) abort();
    v->refs=1; v->mask=mask;
    if(getenv("SUGYA_TRACE")) fprintf(stderr,"new %p refs=1\n",(void*)v);
    return v;
}
Value *sugya_object(size_t count,size_t mask){return alloc_value(count*8,mask);}
Value *sugya_retain(Value *v) {
    if(v->refs==SIZE_MAX) abort();
    ++v->refs;
    if(getenv("SUGYA_TRACE")) fprintf(stderr,"retain %p refs=%zu\n",(void*)v,v->refs);
    return v;
}
void sugya_release(Value *v) {
    --v->refs;
    if(getenv("SUGYA_TRACE")) fprintf(stderr,"release %p refs=%zu\n",(void*)v,v->refs);
    if(v->refs) return;
    for(size_t bits=v->mask,i=0;bits;bits>>=1,++i)
        if(bits&1) sugya_release((Value*)v->fields[i]);
    free(v);
}
static char *data(Value *v){return (char*)v+VALUE_HEADER;}
Value *sugya_copy(const char *s){
    size_t n=strlen(s)+1;
    Value *v=alloc_value(n,0);
    memcpy(data(v),s,n);
    return v;
}
Value *sugya_join(intptr_t a,intptr_t b,int flags) {
    char l[32],r[32];
    if(!(flags&1)) snprintf(l,sizeof l,"%lld",(long long)a);
    if(!(flags&2)) snprintf(r,sizeof r,"%lld",(long long)b);
    char *x=flags&1?data((Value*)a):l,*y=flags&2?data((Value*)b):r;
    size_t m=strlen(x),n=strlen(y);
    if(m>=SIZE_MAX-n) abort();
    Value *v=alloc_value(m+n+1,0);
    memcpy(data(v),x,m);
    memcpy(data(v)+m,y,n+1);
    if(flags&1) sugya_release((Value*)a);
    if(flags&2) sugya_release((Value*)b);
    return v;
}
void sugya_print(Value *v){utf8_console();puts(data(v));sugya_release(v);}

// Used by the ARM64 and Windows backends, since variadic calls differ between systems.
void sugya_print_number(long long n){printf("%lld\n",n);}
