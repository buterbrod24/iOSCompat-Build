import Foundation

// Compiler-owned, copyable storage only. No private witness-table calls.
public enum StorageChecks {
    @inline(never) private static func transfer<T>(_ value: T, verify: (T) -> Bool) -> Bool {
        let source = UnsafeMutablePointer<T>.allocate(capacity: 1)
        let destination = UnsafeMutablePointer<T>.allocate(capacity: 1)
        defer { source.deallocate(); destination.deallocate() }
        source.initialize(to: value)
        destination.moveInitialize(from: source, count: 1)
        // Source is uninitialized after the move.
        let result = verify(destination.pointee)
        destination.deinitialize(count: 1)
        return result
    }

    private final class Token {}
    public static func run() -> [(String, Bool)] {
        var rows: [(String, Bool)] = []
        rows.append(("integer move", transfer(UInt64.max) { $0 == UInt64.max }))
        rows.append(("string move", transfer(String(repeating: "abc", count: 128)) {
            $0 == String(repeating: "abc", count: 128)
        }))
        rows.append(("array move", transfer([1, 2, 3]) { $0 == [1, 2, 3] }))
        let p = UnsafeMutablePointer<Token>.allocate(capacity: 1)
        let q = UnsafeMutablePointer<Token>.allocate(capacity: 1)
        weak var observer: Token?
        do {
            let token = Token()
            observer = token
            p.initialize(to: token)
        }
        rows.append(("initial retention", observer != nil))
        q.initialize(from: p, count: 1)
        p.deinitialize(count: 1)
        rows.append(("copy retains identical reference", observer != nil && q.pointee === observer))
        p.moveInitialize(from: q, count: 1)
        rows.append(("move preserves identity", observer != nil && p.pointee === observer))
        p.deinitialize(count: 1)
        rows.append(("final release", observer == nil))
        p.deallocate()
        q.deallocate()
        return rows
    }
}
