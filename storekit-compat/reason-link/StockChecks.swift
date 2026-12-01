import StoreKit

@inline(never) private func eq<T: Equatable>(_ a: T, _ b: T) -> Bool { a == b }
@inline(never) private func copy<T>(_ a: T) -> T {
    let p = UnsafeMutablePointer<T>.allocate(capacity: 1)
    p.initialize(to: a)
    let result = p.move()
    p.deallocate()
    return result
}
@inline(never) private func erase<T>(_ value: T) -> Any { value }

// Compile the real getter import too, but do not query or create transactions.
@available(iOS 17.0, *)
public func stockReasonGetter(_ transaction: Transaction) -> Transaction.Reason {
    transaction.reason
}

@available(iOS 17.0, *)
@_cdecl("ioscompat_reason_checks")
public func stockChecks() -> Int32 {
    let first = Transaction.Reason.renewal
    let second = Transaction.Reason.renewal
    let erased = erase(first)
    let checks = [
        eq(first, second),
        eq(copy(first), first),
        (erased as? Transaction.Reason).map { eq($0, first) } ?? false,
        ObjectIdentifier(type(of: erased)) == ObjectIdentifier(Transaction.Reason.self),
        MemoryLayout<Transaction.Reason>.size == MemoryLayout<String>.size
          && MemoryLayout<Transaction.Reason>.alignment == MemoryLayout<String>.alignment,
        (0..<10000).allSatisfy { _ in eq(copy(first), second) }
    ]
    return checks.enumerated().reduce(Int32(0)) { $0 | ($1.element ? Int32(1) << $1.offset : 0) }
}
