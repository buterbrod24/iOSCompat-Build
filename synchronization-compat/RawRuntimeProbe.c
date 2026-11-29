#include <dlfcn.h>
#include <stdio.h>
#include <stddef.h>

int main(void) {
    const char *names[] = {
        "swift_initRawStructMetadata",
        "swift_initRawStructMetadata2",
        "swift_initStructMetadata",
        "swift_allocateGenericValueMetadata",
        "swift_checkMetadataState",
        "swift_getGenericMetadata"
    };
    void *image = dlopen("/usr/lib/swift/libswiftCore.dylib", RTLD_LAZY | RTLD_LOCAL);
    if (!image) {
        fprintf(stderr, "ERROR: %s\n", dlerror());
        return 2;
    }
    for (size_t i = 0; i < sizeof(names)/sizeof(names[0]); ++i) {
        dlerror();
        void *address = dlsym(image, names[i]);
        const char *error = dlerror();
        printf("%s %s\n", address && !error ? "PRESENT" : "MISSING", names[i]);
    }
    dlclose(image);
    return 0;
}
