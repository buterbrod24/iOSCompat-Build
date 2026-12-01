import Foundation
import StoreKit

@available(iOS 15.0, *)
extension Product.SubscriptionInfo.RenewalInfo {
    @_silgen_name("$s8StoreKit7ProductV16SubscriptionInfoV07RenewalE0V11renewalDate10Foundation0H0VSgvg")
    public func compatRenewalDate() -> Date? {
        RenewalPayload.date(from: jsonRepresentation)
    }
}
