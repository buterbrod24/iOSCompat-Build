import _Concurrency
// Research entry points use distinct names. Do not patch protocol descriptors.
public extension SerialExecutor {
    @inline(never) func compatSameContext(other: Self) -> Bool { self === other }
}
@_silgen_name("ioscompat_isCurrentExecutor")
private func runtimeIsCurrentExecutor(_ executor: UnownedSerialExecutor) -> Bool
public extension GlobalActor {
    @inline(never) static func compatIsCurrentExecutor() -> Bool {
        runtimeIsCurrentExecutor(Self.shared.unownedExecutor)
    }
    // Fail closed on mismatch. Deliberately stronger than Swift's debug-only assert.
    @inline(never) static func compatAssertIsolated(_ message: @autoclosure () -> String, file: StaticString, line: UInt) {
        precondition(compatIsCurrentExecutor(), message(), file: file, line: line)
    }
}
