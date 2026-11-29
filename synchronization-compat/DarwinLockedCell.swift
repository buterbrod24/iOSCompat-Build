import os
import Foundation

// Stable allocation for os_unfair_lock. Source-level prototype only.
public final class DarwinLockedCell<Value: ~Copyable & Sendable>: @unchecked Sendable {
    private let lock: UnsafeMutablePointer<os_unfair_lock>
    private var cell: CompatCell<Value>

    public init(_ value: consuming Value) {
        lock = .allocate(capacity: 1)
        lock.initialize(to: os_unfair_lock())
        cell = CompatCell(value)
    }

    deinit {
        lock.deinitialize(count: 1)
        lock.deallocate()
    }

    public func withLock<Result: Sendable>(_ body: (inout Value) throws -> Result) rethrows -> Result {
        os_unfair_lock_lock(lock)
        defer { os_unfair_lock_unlock(lock) }
        return try cell.withValue(body)
    }

    public func withLockIfAvailable<Result: Sendable>(_ body: (inout Value) throws -> Result) rethrows -> Result? {
        guard os_unfair_lock_trylock(lock) else { return nil }
        defer { os_unfair_lock_unlock(lock) }
        return .some(try cell.withValue(body))
    }
}
