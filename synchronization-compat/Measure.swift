import Foundation
import Dispatch
import SwiftSynchronizationCompat

private enum Sentinel: Error { case expected }
private final class Token {}
@main struct Measure {
    static func main() {
        let m = CompatMutex(0)
        var rows: [(String, Bool)] = []
        rows.append(("initial", m.withLock { $0 } == 0))
        DispatchQueue.concurrentPerform(iterations: 10000) { _ in
            m.withLock { $0 += 1 }
        }
        rows.append(("concurrent increments", m.withLock { $0 } == 10000))
        rows.append(("try when free", m.withLockIfAvailable { $0 } == 10000))
        let entered = DispatchSemaphore(value: 0)
        let release = DispatchSemaphore(value: 0)
        let finished = DispatchSemaphore(value: 0)
        DispatchQueue.global().async {
            m.withLock { _ in
                entered.signal()
                release.wait()
            }
            finished.signal()
        }
        let acquired = entered.wait(timeout: .now() + 5) == .success
        rows.append(("contention", acquired && m.withLockIfAvailable { $0 } == nil))
        release.signal()
        rows.append(("worker finished", finished.wait(timeout: .now() + 5) == .success))
        var caught = false
        do { try m.withLock { _ in throw Sentinel.expected } }
        catch Sentinel.expected { caught = true }
        catch {}
        rows.append(("throw unlocks", caught && m.withLockIfAvailable { $0 } == 10000))
        let storage = CompatMutex<Token?>(nil)
        weak var weakToken: Token?
        do {
            let t = Token()
            weakToken = t
            storage.withLock { $0 = t }
        }
        rows.append(("retention", weakToken != nil))
        storage.withLock { $0 = nil }
        rows.append(("release", weakToken == nil))
        for (name, ok) in rows { print("\(ok ? "PASS" : "FAIL") \(name)") }
        print("TOTAL \(rows.filter { $0.1 }.count)/\(rows.count)")
        if rows.count != 8 || rows.contains(where: { !$0.1 }) { exit(1) }
    }
}
