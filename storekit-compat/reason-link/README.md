# Isolated experimental StoreKit reason ABI link and device probe

Builds the previous subscription status and renewal date implementations together
with the experimental ReasonValue and its generated metadata and conformance.
The linker creates five aliases, and a separately compiled Apple SDK client
must resolve all five imports to that candidate at the same exported addresses.
The probe deliberately exercises only a constant reason, metadata, generic
equality, existential casts, layout and repeated copies. It never requests,
creates, modifies or validates a purchase. It is not a Duolingo IPA and does
not prove actual transaction getter behavior or full nominal identity with
the Apple type. Never use as a production entitlement or purchase adapter.
The getter fails closed if a real payload lacks a reason. No system files or
third-party app binaries are modified or published.

Run 46672803964 passed the original four static gates. Inspection of the actual linked client revealed an additional weak nominal type descriptor (ReasonVMn) still bound to system StoreKit. Version 0.1.1 covers it and requires exact coverage of all observed reason imports, as well as preservation of the three previous adapter exports. It remains an isolated probe; runtime behavior has not been tested.
