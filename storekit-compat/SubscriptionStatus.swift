import StoreKit

// Candidate for a local compatibility library. Returns real StoreKit data,
// retaining the original VerificationResult in every returned Status.
// This does not grant entitlements or modify receipts or purchase operations.
@available(iOS 15.0, *)
extension Transaction {
    @_silgen_name("$s8StoreKit11TransactionV18subscriptionStatusAA7ProductV16SubscriptionInfoV0E0VSgvg")
    public func compatSubscriptionStatus() async -> Product.SubscriptionInfo.Status? {
        guard let group = subscriptionGroupID else { return nil }
        do {
            let statuses = try await Product.SubscriptionInfo.status(for: group)
            for status in statuses {
                // Use the identifier for matching only. The caller still receives
                // the original signed transaction and its verification state.
                if status.transaction.unsafePayloadValue.originalID == originalID {
                    return status
                }
            }
        } catch {
            return nil
        }
        return nil
    }
}
