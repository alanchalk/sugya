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
// Strings, objects and arrays start with a reference count and a field mask.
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
// An array is an object of three fields: length, capacity and a separate buffer,
// so that it can grow while references to it stay valid. These mask bits are
// beyond the 30 fields of a class.
#define ARRAY ((size_t)1<<(sizeof(size_t)*8-1))
#define COUNTED_ITEMS (ARRAY>>1)
static void free_items(Value *v);
Value *sugya_copy(const char *s);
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
    if(v->mask&ARRAY) { free_items(v); free(v); return; }
    for(size_t bits=v->mask,i=0;bits;bits>>=1,++i)
        if(bits&1) sugya_release((Value*)v->fields[i]);
    free(v);
}
static void fail(const char *message) {
    utf8_console();
    fprintf(stderr,"קשיא: %s\n",message);
    exit(1);
}
static intptr_t *items(Value *v){return (intptr_t*)v->fields[2];}
static void free_items(Value *v) {
    if(v->mask&COUNTED_ITEMS)
        for(intptr_t i=0;i<v->fields[0];++i) sugya_release((Value*)items(v)[i]);
    free(items(v));
}
static void append(Value *a,intptr_t item) {
    if(a->fields[0]==a->fields[1]) {
        size_t capacity=a->fields[1]?(size_t)a->fields[1]*2:4;
        if(capacity>SIZE_MAX/2/sizeof(intptr_t)) fail("אין די זיכרון");
        intptr_t *grown=realloc(items(a),capacity*sizeof *grown);
        if(!grown) fail("אין די זיכרון");
        a->fields[1]=(intptr_t)capacity;
        a->fields[2]=(intptr_t)grown;
    }
    items(a)[a->fields[0]++]=item;
}
static intptr_t *item_at(Value *a,long long i) {
    if(i<0 || i>=a->fields[0]) {
        char message[128];
        snprintf(message,sizeof message,"מקום %lld מחוץ לסדרא שאורכה %lld",i,(long long)a->fields[0]);
        fail(message);
    }
    return items(a)+i;
}
Value *sugya_array(long long count,long long counted) {
    if(count<0) fail("אורך סדרא שלילי");
    if((unsigned long long)count>SIZE_MAX/2/sizeof(intptr_t)) fail("אין די זיכרון");
    Value *a=alloc_value(3*sizeof(intptr_t),ARRAY|(counted?COUNTED_ITEMS:0));
    if(!count) return a;
    intptr_t *buffer=calloc((size_t)count,sizeof *buffer);
    if(!buffer) fail("אין די זיכרון");
    a->fields[0]=a->fields[1]=(intptr_t)count;
    a->fields[2]=(intptr_t)buffer;
    if(counted) {
        // Text never changes in place, so all elements can share one empty text.
        Value *empty=sugya_copy("");
        empty->refs=(size_t)count;
        for(long long i=0;i<count;++i) buffer[i]=(intptr_t)empty;
    }
    return a;
}
// These two build a literal. Only the element is consumed.
Value *sugya_extend(Value *a,intptr_t item){append(a,item);return a;}
Value *sugya_array_of(intptr_t item,long long counted){return sugya_extend(sugya_array(0,counted),item);}
// The functions below consume the array or object, and any value given.
// A returned element is owned by the caller.
long long sugya_length(Value *a) {
    long long n=a->fields[0];
    sugya_release(a);
    return n;
}
long long sugya_add(Value *a,intptr_t item){append(a,item);return sugya_length(a);}
intptr_t sugya_pop(Value *a) {
    if(!a->fields[0]) fail("אין לשלוף מסדרא ריקה");
    intptr_t item=items(a)[--a->fields[0]];
    sugya_release(a);
    return item;
}
intptr_t sugya_get(Value *a,long long i) {
    intptr_t item=*item_at(a,i);
    if(a->mask&COUNTED_ITEMS) sugya_retain((Value*)item);
    sugya_release(a);
    return item;
}
void sugya_set(Value *a,long long i,intptr_t item) {
    intptr_t *place=item_at(a,i),old=*place;
    *place=item;
    if(a->mask&COUNTED_ITEMS) sugya_release((Value*)old);
    sugya_release(a);
}
void sugya_set_field(Value *v,long long i,intptr_t value) {
    intptr_t old=v->fields[i];
    v->fields[i]=value;
    if(v->mask>>i&1) sugya_release((Value*)old);
    sugya_release(v);
}
static char *data(Value *v){return (char*)v+VALUE_HEADER;}
Value *sugya_copy(const char *s) {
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
