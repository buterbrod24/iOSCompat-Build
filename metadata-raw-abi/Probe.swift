import SwiftUI
import Foundation
import Darwin

@main struct MetadataRawProbe: App {
    var body: some Scene { WindowGroup { ProbeView() } }
}

private struct ProbeView: View {
    @State private var report = "Ready — raw descriptor ABI probe"
    @State private var ran = false
    private var path: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("MetadataRawProbe-0.1.0.txt")
    }
    private func persist(_ message: String) {
        report += "\n" + message
        do { try report.write(to: path, atomically: true, encoding: .utf8) }
        catch { report += "\nFAIL journal write" }
    }
    var body: some View {
        VStack(spacing: 16) {
            Text("Metadata Raw Probe 0.1.0").font(.title2.bold())
            Button("Run metadata checks") { ran = true; run() }.disabled(ran)
            if ran { ShareLink(item: path) { Text("Share report") } }
            ScrollView { Text(report).font(.system(.body, design: .monospaced)).textSelection(.enabled) }
        }.padding().onAppear {
            if let previous = try? String(contentsOf: path, encoding: .utf8) {
                report = previous; ran = true
            }
        }
    }
    private typealias Run = @convention(c) (UnsafePointer<CChar>, UnsafePointer<CChar>) -> Int32
    private func run() {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        persist("OS: " + ProcessInfo.processInfo.operatingSystemVersionString)
        guard v.majorVersion == 16 && v.minorVersion == 2 else { persist("STOP: iOS 16.2 only"); return }
        guard let frameworks = Bundle.main.privateFrameworksPath else { persist("FAIL Frameworks missing"); return }
        persist("START raw descriptor tests")
        guard let driver = dlopen(frameworks + "/libMetaDriver.dylib", RTLD_NOW | RTLD_LOCAL | RTLD_FIRST) else {
            persist("FAIL driver: " + (dlerror().map { String(cString: $0) } ?? "unknown")); return
        }
        guard let entry = dlsym(driver, "metadata_run") else { persist("FAIL entry"); return }
        let call = unsafeBitCast(entry, to: Run.self)
        let result = frameworks.withCString { root in path.path.withCString { file in call(root,file) } }
        if let latest = try? String(contentsOf: path, encoding: .utf8) { report = latest }
        persist("Driver result: \(result)")
    }
}
