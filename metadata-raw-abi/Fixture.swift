public protocol Marker { func value() -> Int }
public struct Good: Marker { public init() {} ; public func value() -> Int { 42 } }
public struct Bad { public init() {} }
public struct Box<T> { public let value: T; public init(_ value: T) { self.value = value } }
@inline(never) public func opaqueInt() -> some Equatable { 42 }
@inline(never) public func opaqueString() -> some Equatable { "compat" }
@inline(never) public func opaqueGeneric<T: Equatable>(_ item: T) -> some Equatable { item }
private func metadata<T>(_ type:T.Type) -> UnsafeRawPointer { unsafeBitCast(type, to: UnsafeRawPointer.self) }
private func metadataOf<T>(_ value:T) -> UnsafeRawPointer { metadata(T.self) }
@_cdecl("fixture_metadata") public func fixtureMetadata(_ index:Int32) -> UnsafeRawPointer? {
    switch index {
    case 0: return metadata(Int.self)
    case 1: return metadata(String.self)
    case 2: return metadata(Good.self)
    case 3: return metadata(Bad.self)
    case 4: return metadataOf(opaqueInt())
    case 5: return metadataOf(opaqueString())
    case 6: return metadataOf(opaqueGeneric(42))
    case 7: return metadataOf(opaqueGeneric("abc"))
    default: return nil
    }
}
