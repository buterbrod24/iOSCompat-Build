import SwiftUI
import Foundation
import Darwin

@main struct ReasonProbe: App {
    var body: some Scene { WindowGroup { ProbeView() } }
}

private struct ProbeView: View {
    @State private var report = "Ready — independent StoreKit reason test"
    @State private var ran = false
    private var path: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ReasonProbe-0.1.1.txt")
    }
    private func persist(_ message: String) {
        report += "\n" + message
        do { try report.write(to: path, atomically: true, encoding: .utf8) }
        catch { report += "\nFAIL journal write" }
    }
    var body: some View {
        VStack(spacing: 16) {
            Text("StoreKit Reason Probe 0.1.1").font(.title2.bold())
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
        guard let candidate = dlopen(frameworks + "/libStoreKitCompat.dylib", RTLD_NOW | RTLD_LOCAL | RTLD_FIRST) else {
            persist("FAIL candidate: " + (dlerror().map { String(cString: $0) } ?? "unknown")); return
        }
        let symbols = ["$s8StoreKit11TransactionV6ReasonV7renewalAEvgZ",
                       "$s8StoreKit11TransactionV6ReasonVMa",
                       "$s8StoreKit11TransactionV6ReasonVMn",
                       "$s8StoreKit11TransactionV6ReasonVSQAAMc",
                       "$s8StoreKit11TransactionV6reasonAC6ReasonVvg"]
        for symbol in symbols {
            guard dlsym(candidate, symbol) != nil else { persist("FAIL export " + symbol); return }
        }
        persist("PASS exports 5/5")
        persist("START independent SDK client load")
        guard let client = dlopen(frameworks + "/libStockReasonIOS.dylib", RTLD_NOW | RTLD_LOCAL | RTLD_FIRST) else {
            persist("FAIL client: " + (dlerror().map { String(cString: $0) } ?? "unknown")); return
        }
        guard let entry = dlsym(client, "ioscompat_reason_checks") else { persist("FAIL entry"); return }
        persist("START checks — no transactions or purchases")
        let mask = unsafeBitCast(entry, to: (@convention(c) () -> Int32).self)()
        guard (0...63).contains(mask) else { persist("FAIL invalid mask"); return }
        let names = ["equality", "copy", "existential cast", "metadata identity", "layout", "10k copies"]
        for (i,name) in names.enumerated() { persist((mask & (1 << i) != 0 ? "PASS " : "FAIL ") + name) }
        persist("TOTAL \(mask.nonzeroBitCount)/6")
        // Keep both libraries loaded while their metadata is alive.
    }
}
