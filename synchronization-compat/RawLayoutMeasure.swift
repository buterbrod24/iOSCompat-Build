import Synchronization

@frozen @_rawLayout(like: Value)
public struct RawCellLayout<Value: ~Copyable>: ~Copyable {
    private init() {}
}
@frozen public struct InlineLayout<Value: ~Copyable>: ~Copyable {
    @usableFromInline var handle: UInt32
    @usableFromInline var value: RawCellLayout<Value>
}
private struct Pair { var a: UInt64; var b: UInt8 }
private struct Empty {}
@main struct RawLayoutMeasure {
    @inline(never) static func check<T>(_ type: T.Type) -> Bool {
        let v = (MemoryLayout<T>.size, MemoryLayout<T>.stride, MemoryLayout<T>.alignment)
        let c = (MemoryLayout<RawCellLayout<T>>.size, MemoryLayout<RawCellLayout<T>>.stride, MemoryLayout<RawCellLayout<T>>.alignment)
        let m = (MemoryLayout<InlineLayout<T>>.size, MemoryLayout<InlineLayout<T>>.stride, MemoryLayout<InlineLayout<T>>.alignment)
        let n = (MemoryLayout<Mutex<T>>.size, MemoryLayout<Mutex<T>>.stride, MemoryLayout<Mutex<T>>.alignment)
        let ok = v == c && m == n
        print("\(ok ? "PASS" : "DIFFERENT") \(T.self) value=\(v) raw=\(c) inline=\(m) native=\(n)")
        return ok
    }
    static func main() {
        let checks = [check(UInt8.self), check(UInt32.self), check(UInt64.self), check(Pair.self), check(Empty.self), check(String.self), check(Optional<AnyObject>.self)]
        print("TOTAL \(checks.filter { $0 }.count)/\(checks.count)")
        precondition(checks.allSatisfy { $0 })
    }
}
