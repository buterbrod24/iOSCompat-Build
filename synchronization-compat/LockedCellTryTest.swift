import Foundation
import Dispatch
private enum Expected: Error { case failure }
private struct Resource: ~Copyable { var number: Int }
@main struct LockedCellTryTest {
    static func main() {
        let cell = LockedCell(0)
        precondition(cell.withLockIfAvailable { $0 += 1; return $0 } == 1)
        print("PASS uncontended")
        let entered = DispatchSemaphore(value: 0)
        let release = DispatchSemaphore(value: 0)
        let finished = DispatchSemaphore(value: 0)
        DispatchQueue.global().async {
            cell.withLock { _ in entered.signal(); release.wait() }
            finished.signal()
        }
        precondition(entered.wait(timeout: .now() + 5) == .success)
        let result = cell.withLockIfAvailable { _ -> Int in fatalError("body ran during contention") }
        precondition(result == nil)
        release.signal()
        precondition(finished.wait(timeout: .now() + 5) == .success)
        print("PASS contention skips body")
        precondition(cell.withLockIfAvailable { $0 } == 1)
        print("PASS reacquire")
        do { _ = try cell.withLockIfAvailable { _ -> Int in throw Expected.failure }; fatalError("missing throw") }
        catch Expected.failure {} catch { fatalError("unexpected error") }
        precondition(cell.withLockIfAvailable { $0 } == 1)
        print("PASS unlock after throw")
        let nested: Int?? = cell.withLockIfAvailable { _ in nil as Int? }
        guard case .some(.none) = nested else { fatalError("lost optional result") }
        print("PASS nested optional")
        let resource = LockedCell(Resource(number: 7))
        precondition(resource.withLockIfAvailable { $0.number += 5; return $0.number } == 12)
        print("PASS noncopyable mutation")
    }
}
