import SwiftUI
import Foundation
import Darwin

@main struct PresentationProbe: App {
    var body: some Scene { WindowGroup { ProbeView() } }
}

private struct ProbeView: View {
    @State private var report = "Ready — SwiftUI presentation background probe"
    @State private var ran = false
    private var path: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("PresentationProbe-0.1.0.txt")
    }
    private func persist(_ message: String) {
        report += "\n" + message
        do { try report.write(to: path, atomically: true, encoding: .utf8) }
        catch { report += "\nFAIL journal write" }
    }
    var body: some View {
        VStack(spacing: 16) {
            Text("Presentation Probe 0.1.0").font(.title2.bold())
            Button("Run ABI checks") { ran = true; run() }.disabled(ran)
            if ran { ShareLink(item: path) { Text("Share report") } }
            ScrollView { Text(report).font(.system(.body, design: .monospaced)).textSelection(.enabled) }
        }.padding().onAppear {
            if let previous = try? String(contentsOf: path, encoding: .utf8) {
                report = previous; ran = true
            }
        }
    }
    private func run() {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        persist("OS: " + ProcessInfo.processInfo.operatingSystemVersionString)
        guard v.majorVersion == 16 && v.minorVersion == 2 else { persist("STOP: iOS 16.2 only"); return }
        guard let frameworks = Bundle.main.privateFrameworksPath else { persist("FAIL Frameworks missing"); return }
        persist("START candidate load")
        guard let candidate = dlopen(frameworks + "/libPresentationCompat.dylib", RTLD_NOW | RTLD_LOCAL | RTLD_FIRST) else {
            persist("FAIL candidate: " + (dlerror().map { String(cString: $0) } ?? "unknown")); return
        }
        let base = "$s7SwiftUI4ViewPAAE22presentationBackgroundyQrqd__AA10ShapeStyleRd__lF"
        for symbol in [base, base + "QOMQ"] {
            guard dlsym(candidate, symbol) != nil else { persist("FAIL export " + symbol); return }
        }
        persist("PASS exports 2/2")
        persist("START independent SDK client load")
        guard let client = dlopen(frameworks + "/libPresentationStock.dylib", RTLD_NOW | RTLD_LOCAL | RTLD_FIRST) else {
            persist("FAIL client: " + (dlerror().map { String(cString: $0) } ?? "unknown")); return
        }
        guard let entry = dlsym(client, "ioscompat_presentation_checks") else { persist("FAIL entry"); return }
        persist("START independent opaque metadata checks")
        let mask = unsafeBitCast(entry, to: (@convention(c) () -> Int32).self)()
        guard (0...7).contains(mask) else { persist("FAIL invalid mask"); return }
        let names = ["opaque view construction", "nested view construction", "type reflection"]
        for (i,name) in names.enumerated() { persist((mask & (1 << i) != 0 ? "PASS " : "FAIL ") + name) }
        persist("TOTAL \(mask.nonzeroBitCount)/3")
        // Keep libraries loaded for the lifetime of the metadata.
    }
}
