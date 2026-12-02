import SwiftUI
import Foundation
import Darwin

private final class Tracked {}

@main struct ARCProbe: App {
    var body: some Scene { WindowGroup { ProbeView() } }
}

private struct ProbeView: View {
    @State private var report = "Ready — ARC compatibility research"
    @State private var ran = false
    private var path: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ARCProbe-0.1.0.txt")
    }
    private func persist(_ message: String) {
        report += "\n" + message
        do { try report.write(to: path, atomically: true, encoding: .utf8) }
        catch { report += "\nFAIL journal write" }
    }
    var body: some View {
        VStack(spacing: 16) {
            Text("ARC Probe 0.1.0").font(.title2.bold())
            Button("Run ARC checks") { ran = true; run() }.disabled(ran)
            if ran { ShareLink(item: path) { Text("Share report") } }
            ScrollView { Text(report).font(.system(.body, design: .monospaced)).textSelection(.enabled) }
        }.padding().onAppear {
            if let previous = try? String(contentsOf: path, encoding: .utf8) {
                report = previous; ran = true
            }
        }
    }
    private typealias Check = @convention(c) (UnsafeMutableRawPointer) -> Int32
    @inline(never) private func makeTracked() -> (UnsafeMutableRawPointer, () -> Bool) {
        let obj = Tracked()
        let ptr = Unmanaged.passRetained(obj).toOpaque()
        return (ptr, { [weak obj] in obj != nil })
    }
    private func run() {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        persist("OS: " + ProcessInfo.processInfo.operatingSystemVersionString)
        guard v.majorVersion == 16 && v.minorVersion == 2 else { persist("STOP: iOS 16.2 only"); return }
        guard let frameworks = Bundle.main.privateFrameworksPath else { persist("FAIL Frameworks missing"); return }
        persist("START candidate load")
        guard let candidate = dlopen(frameworks + "/libSwiftARCCompat.dylib", RTLD_NOW | RTLD_LOCAL | RTLD_FIRST) else {
            persist("FAIL candidate: " + (dlerror().map { String(cString: $0) } ?? "unknown")); return
        }
        let groups: [(String,[Int])] = [
            ("release",[1,2,3,4,8,9,10,11,19,20,21,22,23,24,25,26,27,28]),
            ("retain",[1,2,3,5,6,8,9,10,11,12,13,19,20,21,22,23,24,25,26,27,28])
        ]
        for (op,regs) in groups {
            for reg in regs {
                let name = "swift_\(op)_x\(reg)"
                guard dlsym(candidate, name) != nil else { persist("FAIL export " + name); return }
            }
        }
        persist("PASS exports 39/39")
        guard let driver = dlopen(frameworks + "/libARCDriver.dylib", RTLD_NOW | RTLD_LOCAL | RTLD_FIRST) else {
            persist("FAIL driver: " + (dlerror().map { String(cString: $0) } ?? "unknown")); return
        }
        var passed = 0
        for (op,regs) in groups {
            for reg in regs {
                let name = "probe_\(op)_x\(reg)"
                guard let entry = dlsym(driver, name) else { persist("FAIL driver " + name); return }
                let call = unsafeBitCast(entry, to: Check.self)
                let (ptr, alive) = makeTracked()
                persist("START " + name)
                guard alive() else { persist("FAIL initial lifetime"); return }
                let registersOK = call(ptr) == 1
                var lifetimeOK = false
                if op == "retain" {
                    Unmanaged<Tracked>.fromOpaque(ptr).release()
                    if alive() {
                        Unmanaged<Tracked>.fromOpaque(ptr).release()
                        lifetimeOK = !alive()
                    }
                } else {
                    lifetimeOK = !alive()
                }
                persist((registersOK && lifetimeOK ? "PASS " : "FAIL ") + name + " registers=\(registersOK) lifetime=\(lifetimeOK)")
                if registersOK && lifetimeOK { passed += 1 }
                else { persist("STOP after failure"); return }
            }
        }
        persist("TOTAL \(passed)/39")
    }
}
