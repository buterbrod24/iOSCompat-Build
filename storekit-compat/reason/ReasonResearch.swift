import StoreKit

// Candidate functions are intentionally separate from the production package.
// The decoder reads existing StoreKit data and never grants entitlements.
// There is no sound nonoptional result for a missing reason: fail closed.
@available(iOS 15.0, *)
extension Transaction {
    public func researchReason() -> ReasonValue {
        guard let value = ReasonValue.decode(jsonRepresentation) else {
            preconditionFailure("StoreKit reason unavailable; no fabricated value")
        }
        return value
    }
}
