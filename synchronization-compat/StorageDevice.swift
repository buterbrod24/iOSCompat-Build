import SwiftUI
import Foundation

@main struct StorageDevice: App {
    var body: some Scene { WindowGroup { StorageView() } }
}

private struct StorageView: View {
    @State private var report = "Ready"
    @State private var ran = false
    @State private var saved = false
    private var path: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("iOSCompat-StorageReport-0.1.0.txt")
    }
    var body: some View {
        VStack(spacing: 16) {
            Text("Generic Storage Probe 0.1.0").font(.title2.bold())
            Button("Run checks") { ran = true; run() }.disabled(ran)
            if saved { ShareLink(item: path) { Text("Share report") } }
            ScrollView {
                Text(report).font(.system(.body, design: .monospaced))
                    .textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading)
            }
        }.padding().onAppear {
            if let previous = try? String(contentsOf: path, encoding: .utf8) {
                report = previous; ran = true; saved = true
            }
        }
    }
    private func persist(_ text: String) -> Bool {
        report = text
        do {
            try text.write(to: path, atomically: true, encoding: .utf8)
            saved = true; return true
        } catch { saved = false; report += "\nSAVE FAILED"; return false }
    }
    private func run() {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        let header = "Generic Storage Probe 0.1.0\nOS: " + ProcessInfo.processInfo.operatingSystemVersionString
        guard version.majorVersion == 16 && version.minorVersion == 2 else {
            _ = persist(header + "\nSTOP: expected iOS 16.2"); return
        }
        guard persist(header + "\nSTART storage batch") else { return }
        let rows = StorageChecks.run()
        let detail = rows.map { "\($0.1 ? "PASS" : "FAIL") \($0.0)" }.joined(separator: "\n")
        _ = persist(header + "\n" + detail + "\nTOTAL \(rows.filter { $0.1 }.count)/\(rows.count)\nCOMPLETE")
    }
}
