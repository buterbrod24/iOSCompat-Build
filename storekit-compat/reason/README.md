# Transaction reason research
The genuine StoreKit transaction payload contains transactionReason when available.
Apple documents PURCHASE and RENEWAL. Unknown strings are preserved; malformed
or missing values are never recast as a valid purchase or renewal.
The independent research type is NOT nominally identical to StoreKit.Transaction.Reason.
Local Swift 6.2.1 Linux controls passed 15/15 at -Onone and -O. These are parser
and value semantics tests, not StoreKit/device tests.

Apple SDK ARM64 gate: compile the candidate at iOS 16.2 and independent stock
client at iOS 17.0; inspect the two getters, metadata accessor and Equatable
conformance descriptor. Do not alias or patch a third-party app based on
matching getter shapes alone. The metadata/conformance identity and real
transaction behavior require separate validation. No binary aliases or
purchase/receipt alterations, no customer data or third-party app binaries.
