# Legacy witness replacement policy

References: Swift swift-5.7.2-RELEASE, stdlib/public/runtime/Metadata.cpp (installCommonValueWitnesses), include/swift/ABI/ValueWitnessTable.h (publishLayout contract). The model classifies entries assigned by the initializer, not actual changes in pointer identity. The publication contract requires other witness-table stores to precede publication; the implementation of publication was not verified. Local Python 3.13.5 unittest run: six tests passed. No device metadata access or writes, no ABI shim. Earlier accumulated CI tests remain unverified.
