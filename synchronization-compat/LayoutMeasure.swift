import Synchronization
struct Pair { var a: UInt64; var b: UInt8 }
struct Empty {}
func measure<T>(_ t: T.Type) {
    print("\(T.self) value=\(MemoryLayout<T>.size),\(MemoryLayout<T>.stride),\(MemoryLayout<T>.alignment) mutex=\(MemoryLayout<Mutex<T>>.size),\(MemoryLayout<Mutex<T>>.stride),\(MemoryLayout<Mutex<T>>.alignment)")
}
measure(UInt8.self); measure(UInt32.self); measure(UInt64.self); measure(Pair.self); measure(Empty.self); measure(String.self); measure(Optional<AnyObject>.self)
print("handle=\(MemoryLayout<_MutexHandle>.size),\(MemoryLayout<_MutexHandle>.stride),\(MemoryLayout<_MutexHandle>.alignment)")
