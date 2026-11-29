# Raw initializer operand evidence

Executed Swift 6.2.1 RELEASE x86_64-unknown-linux-gnu:
swiftc -swift-version 6 -enable-experimental-feature RawLayout -parse-as-library [-O] -emit-ir RawOperandControl.swift
Both IR outputs show swift_initRawStructMetadata2 with struct flags 0, count 0, raw flags 0. This is the experimental scalar layout, not a measurement of native _Cell on Darwin.

Upstream flags: IsArray=1, MovesAsLike=2, BitwiseBorrowable=4, IsNonPOD=8 (MetadataValues.h).
The scalar layout needs old count -1, not 0, if comparing dimensions alone. Array counts need clamping and signed 32-bit range validation. Five Python unit tests for the count-only translation passed locally. This is not a forwarding shim: VWT flags, inline storage, historical runtime availability and ABI remain unresolved. No system metadata is written.
