import Foundation
import Dispatch
private enum Expected: Error { case failure }
private struct Resource: ~Copyable { var number: Int }
@main struct LockedCellTest {
    static func main() {
        let count = LockedCell(0)
        DispatchQueue.concurrentPerform(iterations: 10000) { _ in count.withLock { $0 += 1 } }
        precondition(count.withLock { $0 } == 10000)
        print("PASS concurrent increments")
        do { try count.withLock { _ in throw Expected.failure }; fatalError("missing throw") } catch Expected.failure {} catch { fatalError("unexpected error") }
        print("PASS throw")
        precondition(count.withLock { $0 } == 10000)
        print("PASS unlock after throw")
        let resource = LockedCell(Resource(number: 7))
        resource.withLock { $0.number += 5 }
        precondition(resource.withLock { $0.number } == 12)
        print("PASS noncopyable mutation")
    }
}
