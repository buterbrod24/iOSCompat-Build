import Foundation

// Ordinary copyable generic storage: baseline only, not a Mutex ABI replacement.
struct LegacyCell<T> { var value: T }
struct LegacyStorage<T> { var handle: UInt32; var cell: LegacyCell<T> }
struct Pair { var a: UInt64; var b: UInt8 }
struct Empty {}
final class Token {}

@inline(never) func check<T>(_ type: T.Type) -> Bool {
    let alignment = MemoryLayout<T>.alignment
    let offset = (4 + alignment - 1) & ~(alignment - 1)
    let expectedSize = offset + MemoryLayout<T>.size
    let expectedAlignment = max(4, alignment)
    let expectedStride = (expectedSize + expectedAlignment - 1) & ~(expectedAlignment - 1)
    let actual = MemoryLayout<LegacyStorage<T>>.offset(of: \.cell)
    // Zero-sized fields need no physical storage; their key-path offset is not an ABI guarantee.
    let offsetOK = MemoryLayout<T>.size == 0 || actual == offset
    let ok = offsetOK && MemoryLayout<LegacyCell<T>>.size == MemoryLayout<T>.size &&
        MemoryLayout<LegacyStorage<T>>.size == expectedSize &&
        MemoryLayout<LegacyStorage<T>>.alignment == expectedAlignment &&
        MemoryLayout<LegacyStorage<T>>.stride == expectedStride
    print("\(ok ? "PASS" : "FAIL") \(T.self) offset=\(String(describing: actual)) size=\(MemoryLayout<LegacyStorage<T>>.size) stride=\(MemoryLayout<LegacyStorage<T>>.stride)")
    return ok
}

@main struct LegacyLayout {
    static func main() {
        var rows = [check(UInt8.self), check(UInt32.self), check(UInt64.self), check(Pair.self), check(Empty.self), check(String.self), check(Optional<AnyObject>.self)]
        weak var weakToken: Token?
        var storage = LegacyStorage(handle: 0, cell: LegacyCell<Token?>(value: nil))
        do { let token = Token(); weakToken = token; storage.cell.value = token }
        rows.append(weakToken != nil && storage.cell.value != nil)
        storage.cell.value = nil
        rows.append(weakToken == nil)
        let count = rows.filter { $0 }.count
        print("TOTAL \(count)/\(rows.count)")
        if count != rows.count { exit(1) }
    }
}
