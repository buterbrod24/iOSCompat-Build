# Isolated experimental StoreKit reason ABI link and device probe

Builds the previous subscription status and renewal date implementations together
with the experimental ReasonValue and its generated metadata and conformance.
The linker creates four aliases, and a separately compiled Apple SDK client
must resolve all four imports to that candidate at the same exported addresses.
The probe deliberately exercises only a constant reason, metadata, generic
equality, existential casts, layout and repeated copies. It never requests,
creates, modifies or validates a purchase. It is not a Duolingo IPA and does
not prove actual transaction getter behavior or full nominal identity with
the Apple type. Never use as a production entitlement or purchase adapter.
The getter fails closed if a real payload lacks a reason. No system files or
third-party app binaries are modified or published.
