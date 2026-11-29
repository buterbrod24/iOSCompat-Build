# Synchronization source-level experiment

Original NSLock-backed reference type, independent module and eight controls for contention, exceptions, ownership and concurrent increments. Not ABI-compatible with Swift 6 Mutex or _Cell; no aliases for their metadata accessors. See upstream Swift stdlib Synchronization/Mutex/Mutex.swift and Synchronization/Cell.swift: noncopyable raw-layout storage and inlined operations require separate ABI investigation. CI and physical device results pending. No third-party app binaries included.
