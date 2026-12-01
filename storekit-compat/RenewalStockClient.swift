import Foundation
import StoreKit
@available(iOS 17.0, *)
public func stockRenewalDate(_ renewal: Product.SubscriptionInfo.RenewalInfo) -> Date? {
    renewal.renewalDate
}
