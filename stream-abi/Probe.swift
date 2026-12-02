import SwiftUI
import Foundation
import Darwin

private let completion = Notification.Name("StreamABICompleted")
private func completed(_ mask: Int32) {
    DispatchQueue.main.async {
        NotificationCenter.default.post(name: completion, object: NSNumber(value: mask))
    }
}
@main struct StreamProbe: App {
    var body: some Scene { WindowGroup { ProbeView() } }
}
private struct ProbeView: View {
    @State private var report = "Ready — independent AsyncStream ABI probe"
    @State private var ran = false
    private var path: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("StreamProbe-0.1.0.txt")
    }
    private func persist(_ message: String) {
        report += "\n" + message
        do { try report.write(to: path, atomically: true, encoding: .utf8) }
        catch { report += "\nFAIL journal write" }
    }
    var body: some View {
        VStack(spacing: 16) {
            Text("Stream Probe 0.1.0").font(.title2.bold())
            Button("Run stream checks") { ran = true; run() }.disabled(ran)
            if ran { ShareLink(item: path) { Text("Share report") } }
            ScrollView { Text(report).font(.system(.body, design: .monospaced)).textSelection(.enabled) }
        }.padding().onAppear {
            if let previous = try? String(contentsOf: path, encoding: .utf8) { report = previous; ran = true }
        }.onReceive(NotificationCenter.default.publisher(for: completion)) { note in
            guard let mask = (note.object as? NSNumber)?.int32Value, (0...1023).contains(mask) else { persist("FAIL result"); return }
            let names = ["FIFO","yield after finish","newest dropped oldest","newest buffer","oldest dropped newest","oldest buffer","throwing normal finish","error propagated","concurrent consumer","throwing buffer"]
            for (i,name) in names.enumerated() { persist((mask & (1 << i) != 0 ? "PASS " : "FAIL ") + name) }
            persist("TOTAL \(mask.nonzeroBitCount)/10")
        }
    }
    private func run() {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        persist("OS: " + ProcessInfo.processInfo.operatingSystemVersionString)
        guard v.majorVersion == 16 && v.minorVersion == 2 else { persist("STOP: iOS 16.2 only"); return }
        guard let f = Bundle.main.privateFrameworksPath else { persist("FAIL Frameworks missing"); return }
        persist("START candidate load")
        guard let candidate = dlopen(f + "/libStreamABICompat.dylib", RTLD_NOW | RTLD_LOCAL | RTLD_FIRST) else { persist("FAIL candidate: " + (dlerror().map { String(cString: $0) } ?? "unknown")); return }
        let symbols = ["$sScS10makeStream2of15bufferingPolicyScSyxG6stream_ScS12ContinuationVyx_G12continuationtxm_AG09BufferingE0Oyx__GtFZ","$sScs10makeStream2of8throwing15bufferingPolicyScsyxs5Error_pG6stream_Scs12ContinuationVyxsAE_p_G12continuationtxm_sAE_pmAI09BufferingF0OyxsAE_p__GtsAE_pRs_rlFZ"]
        for symbol in symbols { guard dlsym(candidate,symbol) != nil else { persist("FAIL export " + symbol); return } }
        persist("PASS exports 2/2")
        persist("START independent SDK client load")
        guard let client = dlopen(f + "/libStreamStock.dylib", RTLD_NOW | RTLD_LOCAL | RTLD_FIRST) else { persist("FAIL client: " + (dlerror().map { String(cString: $0) } ?? "unknown")); return }
        guard let entry = dlsym(client,"ioscompat_stream_start") else { persist("FAIL entry"); return }
        typealias Callback = @convention(c) (Int32) -> Void
        typealias Start = @convention(c) (Callback) -> Void
        persist("START async stream tests")
        let start = unsafeBitCast(entry, to: Start.self)
        start({ mask in completed(mask) })
    }
}
