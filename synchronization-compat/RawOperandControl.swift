@frozen @_rawLayout(like: Value)
public struct RawCellLayout<Value: ~Copyable>: ~Copyable { private init() {} }
public func layout<T>(_ t: T.Type) -> Int { MemoryLayout<RawCellLayout<T>>.size }
