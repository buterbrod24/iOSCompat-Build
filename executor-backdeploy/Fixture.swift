import _Concurrency
import Dispatch

public final class LegacyQueue: SerialExecutor, @unchecked Sendable {
    private let queue: DispatchQueue
    private let key = DispatchSpecificKey<Int>()
    private let id: Int
    public init(_ id: Int) {
        self.id = id
        queue = DispatchQueue(label: "compat.serial.\(id)")
        queue.setSpecific(key: key, value: id)
    }
    public func enqueue(_ job: UnownedJob) {
        let executor = asUnownedSerialExecutor()
        queue.async { job._runSynchronously(on: executor) }
    }
    public func isOnOwnQueue() -> Bool { DispatchQueue.getSpecific(key: key) == id }
}
public actor Worker {
    public nonisolated let executor: LegacyQueue
    public nonisolated var unownedExecutor: UnownedSerialExecutor { executor.asUnownedSerialExecutor() }
    private var seen = Set<Int>()
    private var duplicates = 0
    private var wrongQueue = 0
    public init(_ executor: LegacyQueue) { self.executor = executor }
    public func step(_ n: Int) {
        if !executor.isOnOwnQueue() { wrongQueue += 1 }
        if !seen.insert(n).inserted { duplicates += 1 }
    }
    public func snapshot() -> (Int, Int, Int) { (seen.count, duplicates, wrongQueue) }
}
public func checks() async -> Int32 {
    let a = LegacyQueue(1), b = LegacyQueue(2)
    let x = Worker(a), y = Worker(b)
    await withTaskGroup(of: Void.self) { g in
        for i in 0..<500 {
            g.addTask { await x.step(i) }
            g.addTask { await y.step(i) }
        }
    }
    let p = await x.snapshot(), q = await y.snapshot()
    let r = [p.0 == 500, q.0 == 500, p.1 == 0 && q.1 == 0, p.2 == 0 && q.2 == 0, a !== b]
    return r.enumerated().reduce(Int32(0)) { $0 | ($1.element ? Int32(1) << $1.offset : 0) }
}
@_cdecl("ioscompat_executor_fixture_start")
public func start(_ callback: @escaping @convention(c) (Int32) -> Void) {
    Task { callback(await checks()) }
}
