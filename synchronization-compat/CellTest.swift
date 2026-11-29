final class Counter { var destroyed = 0 }
struct Resource: ~Copyable {
    let counter: Counter
    var number: Int
    deinit { counter.destroyed += 1 }
}
enum ProbeError: Error { case expected }
@main struct Test {
    static func main() {
        let c = Counter()
        var cell = CompatCell(Resource(counter: c, number: 7))
        cell.withValue { $0.number += 5 }
        precondition(cell.withValue { $0.number } == 12)
        do { try cell.withValue { _ in throw ProbeError.expected }; fatalError("no throw") } catch {}
        precondition(cell.withValue { $0.number } == 12)
        precondition(c.destroyed == 0)
        consumeResource(cell.take())
        precondition(c.destroyed == 1)
        print("PASS mutation, throw, access after throw, lifetime before take, lifetime after take")
        var array = CompatCell([1, 2]); array.withValue { $0.append(3) }; let result = array.take(); precondition(result == [1,2,3]); print("PASS array")
    }
    static func consumeResource(_ resource: consuming Resource) { precondition(resource.number == 12) }
}
