import Synchronization

public struct CompatPair {
    public var first: UInt64
    public var second: UInt8
    public init(_ first: UInt64, _ second: UInt8) {
        self.first = first
        self.second = second
    }
}

@inline(never) public func integerControl(_ initial: UInt64) -> UInt64 {
    let mutex = Mutex(initial)
    return mutex.withLock { value in
        value &+= 1
        return value
    }
}

@inline(never) public func genericControl<T>(_ initial: consuming T) -> Int {
    let mutex = Mutex(initial)
    return mutex.withLock { _ in MemoryLayout<T>.size }
}

@inline(never) public func pairControl(_ value: CompatPair) -> Int {
    genericControl(value)
}
