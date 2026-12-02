import SwiftUI
import Foundation
import Darwin

private let completion = Notification.Name("ExecutorBackdeployDone")
private func completed(_ mask: Int32) {
    DispatchQueue.main.async {
        NotificationCenter.default.post(name: completion, object: NSNumber(value: mask))
    }
}
@main struct ExecutorProbe: App {
    var body: some Scene { WindowGroup { ProbeView() } }
}
private struct ProbeView: View {
    @State private var report = "Ready — Executor backdeployment probe"
    @State private var ran = false
    private var path: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("ExecutorBackdeployProbe-0.1.0.txt")
    }
    private func persist(_ message: String) {
        report += "\n" + message
        do { try report.write(to: path, atomically: true, encoding: .utf8) }
        catch { report += "\nFAIL journal write" }
    }
    var body: some View {
        VStack(spacing: 16) {
            Text("Executor Backdeploy Probe").font(.title2.bold())
            Button("Run executor checks") { ran = true; run() }.disabled(ran)
            if ran { ShareLink(item: path) { Text("Share report") } }
            ScrollView { Text(report).font(.system(.body, design: .monospaced)).textSelection(.enabled) }
        }.padding().onAppear {
            if let previous = try? String(contentsOf: path, encoding: .utf8) { report = previous; ran = true }
        }.onReceive(NotificationCenter.default.publisher(for: completion)) { note in
            guard let mask = (note.object as? NSNumber)?.int32Value, (0...31).contains(mask) else { persist("FAIL result"); return }
            let names = ["500 tasks on first actor", "500 tasks on second actor", "no duplicate execution", "correct dispatch queue for each job", "distinct executor objects"]
            for (i,name) in names.enumerated() { persist((mask & (1 << i) != 0 ? "PASS " : "FAIL ") + name) }
            persist("TOTAL \(mask.nonzeroBitCount)/5")
        }
    }
    private func run() {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        persist("OS: " + ProcessInfo.processInfo.operatingSystemVersionString)
        guard v.majorVersion == 16 && v.minorVersion == 2 else { persist("STOP: iOS 16.2 only"); return }
        guard let f = Bundle.main.privateFrameworksPath else { persist("FAIL Frameworks missing"); return }
        persist("START independent fixture load")
        guard let fixture = dlopen(f + "/libExecutorBackdeploy.dylib", RTLD_NOW | RTLD_LOCAL | RTLD_FIRST) else { persist("FAIL fixture: " + (dlerror().map { String(cString: $0) } ?? "unknown")); return }
        guard let entry = dlsym(fixture,"ioscompat_executor_fixture_start") else { persist("FAIL entry"); return }
        typealias Callback = @convention(c) (Int32) -> Void
        typealias Start = @convention(c) (Callback) -> Void
        persist("START 1000 real jobs on two custom serial executors")
        let start = unsafeBitCast(entry, to: Start.self)
        start({ mask in completed(mask) })
    }
}
