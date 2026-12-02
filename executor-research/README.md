# Four callable executor research entrypoints
The Swift 5.7 and 5.9 SDK interfaces differ: two new Executor requirements,
three new SerialExecutor requirements. Five descriptor symbols are not
implemented by this candidate. They require genuine protocol/conformance
compatibility; never fabricate descriptor objects or substitute witness tables.
Two Job conversions preserve the exact existing job context. The default
exclusive-context comparison uses object identity. The assertion calls the
native runtime executor check and uses a fail-closed precondition, deliberately
stronger than the debug-only Swift 5.9 assert. This is not a drop-in replacement.
No system symbol aliases, no signed-pointer manipulations, no isolation bypass,
no third-party app binaries. Linux Swift 6.2.1: six positive tests in each
optimization mode, 1000 real scheduled tasks per mode, two separate negative
processes rejected; five LLVM shape gates passed. No device proof yet.
