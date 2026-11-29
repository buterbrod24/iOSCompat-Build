import Foundation

// Reference-based source prototype, not native Mutex ABI.
public final class LockedCell<Value: ~Copyable>: @unchecked Sendable {
    private let lock = NSLock()
    private var cell: CompatCell<Value>
    public init(_ value: consuming Value) { cell = CompatCell(value) }
    public func withLock<Result>(_ body: (inout Value) throws -> Result) rethrows -> Result {
        lock.lock()
        defer { lock.unlock() }
        return try cell.withValue(body)
    }
}
