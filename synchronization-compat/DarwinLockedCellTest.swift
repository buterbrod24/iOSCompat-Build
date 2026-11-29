import Foundation
import Dispatch

private struct Resource: ~Copyable, Sendable { var number: Int }
private enum Expected: Error { case failure }

@main struct DarwinLockedCellTest {
    static func main() {
        let cell = DarwinLockedCell(0)
        DispatchQueue.concurrentPerform(iterations: 10000) { _ in
            cell.withLock { $0 += 1 }
        }
        precondition(cell.withLock { $0 } == 10000)
        print("PASS concurrent increments")
        let entered = DispatchSemaphore(value: 0)
        let release = DispatchSemaphore(value: 0)
        let finished = DispatchSemaphore(value: 0)
        DispatchQueue.global().async {
            cell.withLock { _ in
                entered.signal()
                precondition(release.wait(timeout: .now() + 5) == .success)
            }
            finished.signal()
        }
        precondition(entered.wait(timeout: .now() + 5) == .success)
        let unavailable = cell.withLockIfAvailable { _ -> Int in fatalError("unexpected acquisition") }
        precondition(unavailable == nil)
        release.signal()
        precondition(finished.wait(timeout: .now() + 5) == .success)
        print("PASS contention")
        precondition(cell.withLockIfAvailable { $0 } == 10000)
        print("PASS reacquire")
        do {
            _ = try cell.withLockIfAvailable { _ -> Int in throw Expected.failure }
            fatalError("missing throw")
        } catch Expected.failure {} catch { fatalError("unexpected error") }
        precondition(cell.withLockIfAvailable { $0 } == 10000)
        print("PASS unlock after throw")
        let nested: Int?? = cell.withLockIfAvailable { _ in nil as Int? }
        guard case .some(.none) = nested else { fatalError("lost optional") }
        print("PASS nested optional")
        let resource = DarwinLockedCell(Resource(number: 7))
        precondition(resource.withLockIfAvailable { $0.number += 5; return $0.number } == 12)
        print("PASS noncopyable mutation")
    }
}
