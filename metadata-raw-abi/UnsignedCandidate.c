#include <stddef.h>
#include <stdint.h>
#if defined(__arm64e__) || __has_feature(ptrauth_calls)
#error This research candidate supports only the raw-descriptor ABI; signed-pointer targets are excluded.
#endif
#define SW __attribute__((swiftcall))
#define EXPORT __attribute__((visibility("default")))
typedef struct { const void *value; size_t state; } Response;
extern const void *swift_conformsToProtocol(const void *, const void *);
extern SW Response swift_getOpaqueTypeMetadata(size_t, const void *const *,const void *,uint32_t);
extern SW const void *swift_getOpaqueTypeConformance(const void *const *,const void *,uint32_t);
extern SW const void *swift_getTypeByMangledNameInContext(const char *,size_t,const void *,const void *const *);
extern SW const void *swift_getTypeByMangledNameInContextInMetadataState(size_t,const char *,size_t,const void *,const void *const *);
// Distinct research symbols. Never strip a signature or substitute system entrypoints.
EXPORT const void *ioscompat_conformsToProtocol2(const void *type,const void *protocol) {
    return swift_conformsToProtocol(type,protocol);
}
EXPORT SW Response ioscompat_getOpaqueTypeMetadata2(size_t request,const void *const *args,const void *descriptor,uint32_t index) {
    return swift_getOpaqueTypeMetadata(request,args,descriptor,index);
}
EXPORT SW const void *ioscompat_getOpaqueTypeConformance2(const void *const *args,const void *descriptor,uint32_t index) {
    return swift_getOpaqueTypeConformance(args,descriptor,index);
}
EXPORT SW const void *ioscompat_getTypeByMangledNameInContext2(const char *name,size_t length,const void *context,const void *const *args) {
    return swift_getTypeByMangledNameInContext(name,length,context,args);
}
EXPORT SW const void *ioscompat_getTypeByMangledNameInContextInMetadataState2(size_t state,const char *name,size_t length,const void *context,const void *const *args) {
    return swift_getTypeByMangledNameInContextInMetadataState(state,name,length,context,args);
}
