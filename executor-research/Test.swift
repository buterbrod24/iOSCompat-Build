import Foundation
import Dispatch
import _Concurrency
@_silgen_name("ioscompat_jobToUnowned") private func candidateUnowned(_ job: consuming Job) -> UnownedJob
@_silgen_name("ioscompat_executorJobToJob") private func candidateJob(_ job: consuming ExecutorJob) -> Job
final class QueueExecutor: SerialExecutor, @unchecked Sendable {
    let queue: DispatchQueue
    init(_ label: String) { queue = DispatchQueue(label: label) }
    func enqueue(_ job: consuming ExecutorJob) {
        let intermediate = candidateJob(job)
        let unowned = candidateUnowned(intermediate)
        let executor = asUnownedSerialExecutor()
        queue.async { unowned.runSynchronously(on: executor) }
    }
}
actor Worker {
    nonisolated let executor: QueueExecutor
    nonisolated var unownedExecutor: UnownedSerialExecutor { executor.asUnownedSerialExecutor() }
    private var count = 0
    init(_ executor: QueueExecutor) { self.executor = executor }
    func increment() { count += 1 }
    func value() -> Int { count }
}
@globalActor actor ResearchActor {
    static let shared = ResearchActor()
    nonisolated let executor = QueueExecutor("research.actor")
    nonisolated var unownedExecutor: UnownedSerialExecutor { executor.asUnownedSerialExecutor() }
    @ResearchActor static func onExecutor() -> Bool {
        ResearchActor.compatAssertIsolated("wrong actor", file: #file, line: #line)
        return ResearchActor.compatIsCurrentExecutor()
    }
}
@main struct Test {
    static func main() async {
        if CommandLine.arguments.contains("--negative") {
            await Task.detached { ResearchActor.compatAssertIsolated("wrong actor", file: #file, line: #line) }.value
            print("FAIL wrong executor accepted")
            exit(0)
        }
        let a = QueueExecutor("a"), b = QueueExecutor("b")
        let w = Worker(a)
        var results: [(String,Bool)] = []
        results.append(("same executor",a.compatSameContext(other:a)))
        results.append(("distinct executors",!a.compatSameContext(other:b)))
        results.append(("native default comparison",a.compatSameContext(other:b) == a.isSameExclusiveExecutionContext(other:b)))
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<1000 { group.addTask { await w.increment() } }
        }
        results.append(("1000 real jobs run exactly once", await w.value() == 1000))
        results.append(("custom global actor isolated", await ResearchActor.onExecutor()))
        results.append(("main actor isolated", await MainActor.run { MainActor.compatIsCurrentExecutor() }))
        for (n,v) in results { print("\(v ? "PASS" : "FAIL") \(n)") }
        print("TOTAL \(results.filter{$0.1}.count)/\(results.count)")
        if results.contains(where:{!$0.1}) { exit(1) }
    }
}
