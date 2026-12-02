import _Concurrency
import Dispatch
@available(iOS 17.0, macOS 14.0, *)
@inline(never) public func stockUnowned(_ job: consuming Job) -> UnownedJob { UnownedJob(job) }
@available(iOS 17.0, macOS 14.0, *)
@inline(never) public func stockJob(_ job: consuming ExecutorJob) -> Job { Job(job) }
@available(iOS 17.0, macOS 14.0, *)
@inline(never) public func stockEqual<E: SerialExecutor>(_ a: E, _ b: E) -> Bool { a.isSameExclusiveExecutionContext(other: b) }
@available(iOS 17.0, macOS 14.0, *)
@inline(never) public func stockAssert<A: GlobalActor>(_ actor: A.Type, _ message: @autoclosure () -> String, file: StaticString, line: UInt) { A.assertIsolated(message(), file: file, line: line) }
@available(iOS 17.0, macOS 14.0, *)
public final class StockExecutor: SerialExecutor, @unchecked Sendable {
    private let queue = DispatchQueue(label: "stock.executor")
    public init() {}
    public func enqueue(_ job: UnownedJob) {
        let executor = asUnownedSerialExecutor()
        queue.async { job.runSynchronously(on: executor) }
    }
}
