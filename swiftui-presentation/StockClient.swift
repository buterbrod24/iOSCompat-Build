import SwiftUI

// Independent client compiled against the stock Apple SDK.
@available(iOS 16.4, *)
@inline(never)
public func stockModifier<V: View, S: ShapeStyle>(_ view: V, _ style: S) -> some View {
    view.presentationBackground(style)
}

// Exercise a nested opaque type and generic SwiftUI view construction.
// This is an isolated probe, not a third-party application.
@available(iOS 16.4, *)
@inline(never)
public func stockNested() -> some View {
    VStack {
        stockModifier(Text("Presentation compatibility"), Color.clear)
    }
}

@available(iOS 16.4, *)
@_cdecl("ioscompat_presentation_checks")
public func stockChecks() -> Int32 {
    let v = stockModifier(Text("Check"), Color.clear)
    let w = stockNested()
    let a: AnyView = AnyView(v)
    let b: AnyView = AnyView(w)
    withExtendedLifetime((a,b)) {}
    return (MemoryLayout.size(ofValue: v) > 0 ? 1 : 0)
         | (MemoryLayout.size(ofValue: w) > 0 ? 2 : 0)
         | (String(reflecting: type(of: v)).isEmpty ? 0 : 4)
}
