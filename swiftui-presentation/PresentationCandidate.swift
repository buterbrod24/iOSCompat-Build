import SwiftUI

// Compatibility fallback: preserve the entire original view and its state.
// iOS 16.2 does not support presentationBackground styling.
// Both the callable and its genuine compiler-generated opaque descriptor
// must be supplied by the same module. Never fabricate a descriptor.
@available(iOS 16.0, *)
public extension View {
    @inline(never)
    func compatPresentationBackground<S: ShapeStyle>(_ style: S) -> some View {
        self
    }
}
