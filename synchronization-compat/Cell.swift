public struct CompatCell<Value: ~Copyable>: ~Copyable {
    private var value: Value
    public init(_ value: consuming Value) { self.value = value }
    public mutating func withValue<Result>(_ body: (inout Value) throws -> Result) rethrows -> Result { try body(&value) }
    public consuming func take() -> Value { value }
}
