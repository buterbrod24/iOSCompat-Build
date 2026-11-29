# Native ownership control

Seven proposed checks of a compiler-owned noncopyable resource in native Synchronization.Mutex: initialization, mutation, no premature destruction, thrown error propagation, reacquisition after error, and exactly one destructor after function scope. The native modern macOS runtime serves as the reference; debug and optimized builds are configured. This does not inspect or construct private value witness tables and does not establish iOS 16.2 support. Compilation and execution pending. No third-party binaries are committed.
