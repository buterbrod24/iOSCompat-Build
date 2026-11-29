# Nonblocking source prototype

Locally compiled equivalent source with Swift 6.2.1 RELEASE x86_64 Linux, swift-version 6, parse-as-library, Onone and O. Both runs completed within a 15-second timeout and printed six PASS lines. Contention is synchronized by semaphores rather than sleeps. Explicit Optional.some preserves nested optional results. This is still a reference-based NSLock prototype with experimental unchecked Sendable, not the native Mutex ABI; no iOS device execution or Darwin compile confirmed.
