import Foundation
import Synchronization

private final class Counter: @unchecked Sendable {
    private let lock = NSLock()
    private var count = 0
    func increment() { lock.lock(); defer { lock.unlock() }; count += 1 }
    func read() -> Int { lock.lock(); defer { lock.unlock() }; return count }
}

private struct Resource: ~Copyable {
    let counter: Counter
    var value: Int
    deinit { counter.increment() }
}

private enum Sentinel: Error { case expected }

@inline(never)
private func exercise(_ counter: Counter) -> [(String, Bool)] {
    let mutex = Mutex(Resource(counter: counter, value: 7))
    var rows: [(String, Bool)] = []
    rows.append(("initial value", mutex.withLock { $0.value } == 7))
    mutex.withLock { $0.value += 5 }
    rows.append(("mutation", mutex.withLock { $0.value } == 12))
    rows.append(("alive while locked", counter.read() == 0))
    var caught = false
    do {
        try mutex.withLock { _ in throw Sentinel.expected }
    } catch Sentinel.expected {
        caught = true
    } catch {}
    rows.append(("exception propagated", caught))
    rows.append(("lock released after exception", mutex.withLockIfAvailable { $0.value } == 12))
    rows.append(("no premature destruction", counter.read() == 0))
    return rows
}

@main struct OwnershipMeasure {
    static func main() {
        let counter = Counter()
        var rows = exercise(counter)
        rows.append(("exactly one destruction after scope", counter.read() == 1))
        for (name, ok) in rows {
            print("\(ok ? "PASS" : "FAIL") \(name)")
        }
        let passed = rows.filter { $0.1 }.count
        print("TOTAL \(passed)/\(rows.count)")
        if passed != 7 || rows.count != 7 { exit(1) }
    }
}
