import Synchronization

// Ask the compiler for real metadata, never fabricate or dereference ABI tables.
@inline(never)
public func mutexLayout<T>(_ type: T.Type) -> (Int, Int, Int) {
    (MemoryLayout<Mutex<T>>.size,
     MemoryLayout<Mutex<T>>.stride,
     MemoryLayout<Mutex<T>>.alignment)
}

@inline(never)
public func cellLayout<T>(_ type: T.Type) -> (Int, Int, Int) {
    (MemoryLayout<_Cell<T>>.size,
     MemoryLayout<_Cell<T>>.stride,
     MemoryLayout<_Cell<T>>.alignment)
}

public struct MetadataPair {
    public var a: UInt64
    public var b: UInt8
}
public struct MetadataEmpty {}

@main struct MetadataControl {
    static func check<T>(_ type: T.Type) -> Bool {
        let v = (MemoryLayout<T>.size, MemoryLayout<T>.stride, MemoryLayout<T>.alignment)
        let c = cellLayout(type)
        let m = mutexLayout(type)
        let valid = c.0 == v.0 && c.1 == v.1 && c.2 == v.2 &&
            m.0 >= v.0 && m.1 >= m.0 && m.2 >= v.2 &&
            m.2 > 0 && m.1 % m.2 == 0
        print("\(valid ? "PASS" : "FAIL") \(T.self) value=\(v) cell=\(c) mutex=\(m)")
        return valid
    }
    static func main() {
        let rows = [check(UInt8.self), check(UInt64.self), check(String.self),
                    check(MetadataPair.self), check(MetadataEmpty.self),
                    check(Optional<AnyObject>.self)]
        let passed = rows.filter { $0 }.count
        print("TOTAL \(passed)/\(rows.count)")
        if passed != rows.count { fatalError("Layout control failed") }
    }
}
