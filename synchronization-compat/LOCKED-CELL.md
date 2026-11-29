# LockedCell source prototype

Verified locally with Swift 6.2.1 x86_64 Linux using -swift-version 6 -parse-as-library, both -Onone and -O, with a 15 second execution timeout. Four checks passed per build. This is a reference-based NSLock wrapper, not native inline Mutex ABI. Unchecked Sendable is experimental: references escaping through closure results are not isolated, and reentrant access can deadlock. No ARM64 or physical iOS execution has been verified. Do not use as a binary replacement.
