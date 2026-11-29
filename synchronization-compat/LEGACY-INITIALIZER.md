# Swift 5.7.2 ordinary struct initialization boundary

Reference: https://github.com/swiftlang/swift/blob/swift-5.7.2-RELEASE/stdlib/public/runtime/Metadata.cpp

Inspected swift_initStructMetadata and getMutableVWTableForInit. Ordinary initialization computes field layout and offsets, selects extra inhabitants, obtains mutable witnesses, calls installCommonValueWitnesses and publishes layout. The helper either reuses a table explicitly marked mutable or allocates permanent metadata memory and copies the table before changing the metadata's witness pointer. Modern raw initialization instead preserves existing witness functions. Ordinary initialization is not a transparent substitute.

The new offline gate models necessary conditions only. It rejects missing runtime evidence, witness replacement, unknown ownership behavior, and unmatched layout. Even all positive inputs return REVIEW_REQUIRED, not SAFE. No runtime writes or fabricated metadata. No iOS 16.2 execution.
