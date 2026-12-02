// Swift 5.9 initializers transfer the Builtin.Job context unchanged.
// Separate research names; do not fabricate jobs.
#if defined(__arm64e__) || __has_feature(ptrauth_calls)
#error Signed-pointer ABI is not covered by this research.
#endif
#define EXPORT __attribute__((visibility("default"),swiftcall))
EXPORT void *ioscompat_jobToUnowned(void *context) { return context; }
EXPORT void *ioscompat_executorJobToJob(void *context) { return context; }
#include <stdbool.h>
typedef struct { const void *identity; const void *implementation; } ExecutorRef;
extern __attribute__((swiftcall)) bool swift_task_isCurrentExecutor(ExecutorRef executor);
EXPORT bool ioscompat_isCurrentExecutor(ExecutorRef executor) { return swift_task_isCurrentExecutor(executor); }
