import StoreKit
@available(iOS 17.0, *)
public func stockStatus(_ transaction: Transaction) async -> Product.SubscriptionInfo.Status? {
    await transaction.subscriptionStatus
}
