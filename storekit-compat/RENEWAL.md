# Renewal date candidate
The iOS 16.2 SDK exposes RenewalInfo.jsonRepresentation. Decode its actual
renewalDate field as integer Unix milliseconds. Missing or invalid fields
return nil. No invented subscription status or expiry date; callers remain
responsible for checking StoreKit verification results. No receipt changes.
Linux Swift 6.2.1 parser tests: 12/12 passed. ARM64 build and independent
stock client signature comparison are separate gates, not device validation.
Transaction.Reason remains unresolved (nominal type and conformance identity).
