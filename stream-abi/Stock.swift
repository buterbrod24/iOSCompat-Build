import _Concurrency
private enum Expected: Error { case failure }
@available(iOS 17.0, *)
private func collect<T>(_ stream: AsyncStream<T>) async -> [T] {
    var values: [T] = []
    for await x in stream { values.append(x) }
    return values
}
@available(iOS 17.0, *)
private func collectThrowing<T>(_ stream: AsyncThrowingStream<T, Error>) async throws -> [T] {
    var values: [T] = []
    for try await x in stream { values.append(x) }
    return values
}
@available(iOS 17.0, *)
private func checks() async -> Int32 {
    var results: [Bool] = []
    let a = AsyncStream.makeStream(of: Int.self, bufferingPolicy: .unbounded)
    for n in 0..<100 { a.continuation.yield(n) }
    a.continuation.finish()
    results.append(await collect(a.stream) == Array(0..<100))
    if case .terminated = a.continuation.yield(101) { results.append(true) } else { results.append(false) }
    let b = AsyncStream.makeStream(of: Int.self, bufferingPolicy: .bufferingNewest(2))
    b.continuation.yield(1); b.continuation.yield(2)
    if case .dropped(let v) = b.continuation.yield(3) { results.append(v == 1) } else { results.append(false) }
    b.continuation.finish()
    results.append(await collect(b.stream) == [2,3])
    let c = AsyncStream.makeStream(of: Int.self, bufferingPolicy: .bufferingOldest(2))
    c.continuation.yield(1); c.continuation.yield(2)
    if case .dropped(let v) = c.continuation.yield(3) { results.append(v == 3) } else { results.append(false) }
    c.continuation.finish()
    results.append(await collect(c.stream) == [1,2])
    let d = AsyncThrowingStream.makeStream(of: String.self, throwing: Error.self, bufferingPolicy: .unbounded)
    d.continuation.yield("a"); d.continuation.yield("b"); d.continuation.finish()
    do { let v = try await collectThrowing(d.stream); results.append(v == ["a","b"]) } catch { results.append(false) }
    let e = AsyncThrowingStream.makeStream(of: Int.self, throwing: Error.self, bufferingPolicy: .unbounded)
    e.continuation.yield(42); e.continuation.finish(throwing: Expected.failure)
    var received: [Int] = []
    do { for try await v in e.stream { received.append(v) }; results.append(false) }
    catch Expected.failure { results.append(received == [42]) } catch { results.append(false) }
    let f = AsyncStream.makeStream(of: Int.self, bufferingPolicy: .unbounded)
    let task = Task { await collect(f.stream) }
    await Task.yield()
    f.continuation.yield(9); f.continuation.finish()
    results.append(await task.value == [9])
    let g = AsyncThrowingStream.makeStream(of: Int.self, throwing: Error.self, bufferingPolicy: .bufferingNewest(1))
    g.continuation.yield(7); g.continuation.yield(8); g.continuation.finish()
    do { let v = try await collectThrowing(g.stream); results.append(v == [8]) } catch { results.append(false) }
    return results.enumerated().reduce(Int32(0)) { $0 | ($1.element ? Int32(1) << $1.offset : 0) }
}
@available(iOS 17.0, *)
@_cdecl("ioscompat_stream_start")
public func start(_ callback: @escaping @convention(c) (Int32) -> Void) {
    Task { callback(await checks()) }
}
