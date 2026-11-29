# Raw-layout metadata experiment

Actually compiled and executed RawLayoutMeasure.swift on Swift 6.2.1 RELEASE x86_64-unknown-linux-gnu, with -swift-version 6 -enable-experimental-feature RawLayout -parse-as-library, both -Onone and -O. Both runs printed TOTAL 7/7. Without experimental flag, a minimal raw-layout declaration failed with `the '@_rawLayout' attribute is experimental`. Both emitted IR files declare `swift_initRawStructMetadata2(ptr, i64, ptr, i64, i64)` returning void. This additional runtime dependency must be checked on iOS 16.2, not assumed absent. RawCellLayout is never instantiated; no payload initialization, locking or destruction tested. Layout matches are only measurements: native Mutex ABI, descriptors, witnesses and Darwin lock semantics remain unverified. No binary shim or system modifications.

Observed inline/native size/stride/alignment: UInt8 5/8/4; UInt32 8/8/4; UInt64 16/16/8; Pair 17/24/8; Empty 4/4/4; String 24/24/8; Optional<AnyObject> 16/16/8.
