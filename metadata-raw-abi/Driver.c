#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include <dlfcn.h>
#include <string.h>
#include <stdarg.h>

typedef struct { const void *value; size_t state; } Response;
typedef const void *(*Conforms)(const void *,const void *);
typedef Response (__attribute__((swiftcall)) *OpaqueMetadata)(size_t,const void *const *,const void *,uint32_t);
typedef const void *(__attribute__((swiftcall)) *OpaqueConformance)(const void *const *,const void *,uint32_t);
typedef const void *(__attribute__((swiftcall)) *Lookup)(const char *,size_t,const void *,const void *const *);
typedef const void *(__attribute__((swiftcall)) *LookupState)(size_t,const char *,size_t,const void *,const void *const *);
typedef const void *(*FixtureMetadata)(int32_t);
static void logline(FILE *f,const char *fmt,...) {
    va_list ap;va_start(ap,fmt);vfprintf(f,fmt,ap);va_end(ap);fputc('\n',f);fflush(f);
}
#define LOAD(T,V,H,N) T V=(T)dlsym(H,N); if(!V){logline(f,"FAIL missing %s",N);goto done;}
#define CHECK(N,E) do {logline(f,"START %s",N);int ok=!!(E);total++;passed+=ok;logline(f,"%s %s",ok?"PASS":"FAIL",N);if(!ok)goto done;}while(0)
__attribute__((visibility("default"))) int32_t metadata_run(const char *frameworks,const char *report) {
    FILE *f=fopen(report,"a");
    if(!f)return -1;
    int passed=0,total=0;
    char path[4096];
    void *fixture=NULL,*candidate=NULL,*core=NULL;
    if(snprintf(path,sizeof(path),"%s/libMetaFixture.dylib",frameworks)>=(int)sizeof(path))goto done;
    fixture=dlopen(path,RTLD_NOW|RTLD_LOCAL|RTLD_FIRST);
    if(!fixture){logline(f,"FAIL fixture: %s",dlerror());goto done;}
    if(snprintf(path,sizeof(path),"%s/libMetaRawCandidate.dylib",frameworks)>=(int)sizeof(path))goto done;
    candidate=dlopen(path,RTLD_NOW|RTLD_LOCAL|RTLD_FIRST);
    if(!candidate){logline(f,"FAIL candidate: %s",dlerror());goto done;}
    core=dlopen("/usr/lib/swift/libswiftCore.dylib",RTLD_NOW|RTLD_LOCAL|RTLD_FIRST);
    if(!core){logline(f,"FAIL native runtime: %s",dlerror());goto done;}
    LOAD(FixtureMetadata,meta,fixture,"fixture_metadata")
    LOAD(const void *,protocol,fixture,"$s11MetaFixture6MarkerMp")
    LOAD(const void *,box,fixture,"$s11MetaFixture3BoxVMn")
    LOAD(const void *,eq,core,"$sSQMp")
    LOAD(const void *,oi,fixture,"$s11MetaFixture9opaqueIntQryFQOMQ")
    LOAD(const void *,os,fixture,"$s11MetaFixture12opaqueStringQryFQOMQ")
    LOAD(const void *,og,fixture,"$s11MetaFixture13opaqueGenericyQrxSQRzlFQOMQ")
    LOAD(Conforms,c,core,"swift_conformsToProtocol")
    LOAD(Conforms,c2,candidate,"ioscompat_conformsToProtocol2")
    LOAD(OpaqueMetadata,m,core,"swift_getOpaqueTypeMetadata")
    LOAD(OpaqueMetadata,m2,candidate,"ioscompat_getOpaqueTypeMetadata2")
    LOAD(OpaqueConformance,w,core,"swift_getOpaqueTypeConformance")
    LOAD(OpaqueConformance,w2,candidate,"ioscompat_getOpaqueTypeConformance2")
    LOAD(Lookup,l,core,"swift_getTypeByMangledNameInContext")
    LOAD(Lookup,l2,candidate,"ioscompat_getTypeByMangledNameInContext2")
    LOAD(LookupState,s,core,"swift_getTypeByMangledNameInContextInMetadataState")
    LOAD(LookupState,s2,candidate,"ioscompat_getTypeByMangledNameInContextInMetadataState2")
    logline(f,"PASS exports 5/5; real compiler descriptors and legacy runtime");
    const void *good=NULL;
    CHECK("protocol positive genuine witness",(good=c(meta(2),protocol))&&good==c2(meta(2),protocol));
    CHECK("protocol negative",!c(meta(3),protocol)&&!c2(meta(3),protocol));
    const char *names[]={"Si","SS"};
    for(int i=0;i<2;i++){
        const void *args[]={meta(i)};
        CHECK(i?"lookup String":"lookup Int",l(names[i],2,0,0)==meta(i)&&l2(names[i],2,0,0)==meta(i));
        CHECK(i?"lookup generic String":"lookup generic Int",l("x",1,box,args)==meta(i)&&l2("x",1,box,args)==meta(i));
        CHECK(i?"state complete String":"state complete Int",s(0,names[i],2,0,0)==meta(i)&&s2(0,names[i],2,0,0)==meta(i));
        CHECK(i?"state generic String":"state generic Int",s(0,"x",1,box,args)==meta(i)&&s2(0,"x",1,box,args)==meta(i));
        const void *descriptor=i?os:oi;
        Response a,b;
        CHECK(i?"opaque String metadata":"opaque Int metadata",(a=m(0,0,descriptor,0),b=m2(0,0,descriptor,0),a.value==meta(i+4)&&b.value==a.value&&a.state==0&&b.state==0));
        const void *wa,*wb,*expected;
        CHECK(i?"opaque String witness":"opaque Int witness",(wa=w(0,descriptor,1),wb=w2(0,descriptor,1),expected=c(meta(i),eq),wa&&wa==wb&&wa==expected));
        const void *gargs[]={meta(i),expected};
        CHECK(i?"generic opaque String metadata":"generic opaque Int metadata",(a=m(0,gargs,og,0),b=m2(0,gargs,og,0),a.value==meta(i+6)&&b.value==a.value&&a.state==0&&b.state==0));
        CHECK(i?"generic opaque String witness":"generic opaque Int witness",(wa=w(gargs,og,1),wb=w2(gargs,og,1),wa&&wa==wb&&wa==expected));
    }
done:
    logline(f,"TOTAL %d/18",passed);
    logline(f,"%s",passed==18&&total==18?"COMPLETE":"INCOMPLETE");
    fclose(f);
    // Keep handles alive: Swift metadata and conformances can outlive the caller.
    return passed;
}
