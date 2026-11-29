# Raw-layout runtime ABI gate

Official declaration reference: https://github.com/swiftlang/swift/blob/main/include/swift/Runtime/Metadata.h . The original initializer takes an int32_t count; version 2 takes intptr_t count and RawLayoutFlags. A forwarding implementation cannot be justified by names or argument widths alone. The implementation and historical availability remain to be verified; the public header is not a device export inventory.

RawRuntimeProbe.c performs only symbol lookup in the system Swift core image, without calling any private function or reading or mutating metadata. Compile as a diagnostic command-line binary for arm64 iOS 16.2; execution requires an appropriate authorized device environment. It does not install a dylib or patch system files. No device results yet. A missing original initializer would rule out direct forwarding to it. Presence of either initializer is not proof of semantic compatibility.
