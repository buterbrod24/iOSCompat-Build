# Native resilient witness backdeployment experiment
Swift 5.7 Metadata.cpp initializeResilientWitnessTable explicitly skips
NULL requirement descriptors introduced by newer protocols. It rejects a
non-null descriptor outside the actual protocol's requirement range.
This project checks the compiler-generated weak-import mechanism using
an original independent executor with a real DispatchQueue, old
UnownedJob scheduling, and 1000 jobs split across two actors. No
fabricated descriptors, system changes, or bypass of actor isolation.
The fixture is compiled for iOS 16.2 with a modern SDK. The strict gate
requires all five additional 5.9 descriptors to be present as weak imports,
and all four legacy descriptor references to be native required imports.
If compiler emission differs, the build must stop rather than produce a
misleading probe. Local Linux Swift 6.2.1 tests: 5/5 at -Onone and -O.
This does not modify any application, and is not proof of arbitrary modern
conformance compatibility. The device report must be reviewed separately.
Source: https://github.com/swiftlang/swift/blob/swift-5.7-RELEASE/stdlib/public/runtime/Metadata.cpp
