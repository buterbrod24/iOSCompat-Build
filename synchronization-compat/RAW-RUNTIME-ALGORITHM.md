# Raw initializer comparison

Source inspected: https://github.com/swiftlang/swift/blob/main/stdlib/public/runtime/Metadata.cpp (main, retrieved 2026-11-29).
Both initializers obtain a mutable witness table through getMutableVWTableForInit and preserve its function entries. Version 1 uses count >= 0 for array layout; version 2 uses an explicit array flag and clamps negative array counts to zero. Version 2 additionally derives takability from the like type when requested, sets borrowability and POD from raw flags, and adjusts inline storage using the size and like-type flags. Both propagate extra inhabitant count. These differences preclude unconditional forwarding. In particular, do not assume the current upstream implementation matches the historical Darwin runtime.

Next gate: inspect exact historical runtime exports and generated flags at each call site. No real metadata writes, forwarding shim, or binary compatibility claimed.
