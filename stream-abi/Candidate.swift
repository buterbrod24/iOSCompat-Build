import _Concurrency
@available(iOS 16.0, *)
public extension AsyncStream {
    @inline(never) static func compatMakeStream(of type: Element.Type, bufferingPolicy: Continuation.BufferingPolicy) -> (stream: Self, continuation: Continuation) {
        var captured: Continuation?
        let stream = Self(type, bufferingPolicy: bufferingPolicy) { captured = $0 }
        guard let continuation = captured else { preconditionFailure("No continuation") }
        return (stream, continuation)
    }
}
@available(iOS 16.0, *)
public extension AsyncThrowingStream where Failure == Error {
    @inline(never) static func compatMakeStream(of type: Element.Type, throwing: Failure.Type, bufferingPolicy: Continuation.BufferingPolicy) -> (stream: Self, continuation: Continuation) {
        var captured: Continuation?
        let stream = Self(type, bufferingPolicy: bufferingPolicy) { captured = $0 }
        guard let continuation = captured else { preconditionFailure("No continuation") }
        return (stream, continuation)
    }
}
