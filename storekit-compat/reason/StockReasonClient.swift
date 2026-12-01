import StoreKit

@available(iOS 17.0, *)
public func stockReason(_ transaction: Transaction) -> Transaction.Reason {
    transaction.reason
}

@available(iOS 17.0, *)
public func stockRenewal() -> Transaction.Reason {
    Transaction.Reason.renewal
}

@inline(never)
public func equal<T: Equatable>(_ a: T, _ b: T) -> Bool { a == b }

@available(iOS 17.0, *)
public func stockIsRenewal(_ transaction: Transaction) -> Bool {
    equal(transaction.reason, Transaction.Reason.renewal)
}
