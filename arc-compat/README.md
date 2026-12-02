# ARM64 ARC compatibility research
Original conservative wrappers delegate real reference counting to the system
swift_retain/swift_release. They assume the suffix identifies an input register
and preserve all GPRs except the reserved platform register (never touched),
caller link register handled normally, all SIMD registers and floating/condition
state. x16/x17 can be clobbered by external linker stubs, x19-x28 are preserved
by the ordinary C ABI. This is a hypothesis, not a confirmed Apple private ABI.
The driver checks registers and real object lifetimes with synthetic Swift
objects. It does not modify any app or system library. No metadata adapters,
DRM, purchase or account changes. Do not inject into apps before verification.
