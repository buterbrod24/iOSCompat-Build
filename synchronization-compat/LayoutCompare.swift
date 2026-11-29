import Synchronization
import Foundation

private struct BaselineCell<T> { var value: T }
private struct BaselineStorage<T> { var handle: UInt32; var cell: BaselineCell<T> }
private struct Pair { var a: UInt64; var b: UInt8 }
private struct Empty {}

@inline(never) private func compare<T>(_ type: T.Type) -> Bool {
    let candidate = (MemoryLayout<BaselineStorage<T>>.size,
                     MemoryLayout<BaselineStorage<T>>.stride,
                     MemoryLayout<BaselineStorage<T>>.alignment)
    let native = (MemoryLayout<Mutex<T>>.size,
                  MemoryLayout<Mutex<T>>.stride,
                  MemoryLayout<Mutex<T>>.alignment)
    let match = candidate == native
    print("\(match ? "MATCH" : "DIFFERENT") \(T.self) baseline=\(candidate) native=\(native)")
    return match
}

@main struct LayoutCompare {
    static func main() {
        let rows = [compare(UInt8.self), compare(UInt32.self), compare(UInt64.self),
                    compare(Pair.self), compare(Empty.self), compare(String.self),
                    compare(Optional<AnyObject>.self)]
        print("MATCHES \(rows.filter { $0 }.count)/\(rows.count)")
        // Different layouts are valid research results, not a harness failure.
    }
}
