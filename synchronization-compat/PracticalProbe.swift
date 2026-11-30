import UIKit
import Darwin
import Foundation

@main final class PracticalProbe: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    private let log = UITextView()
    private let report = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("iOSCompat-PracticalReport-0.1.0.txt")
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        let w = UIWindow(frame: UIScreen.main.bounds)
        let host = UIViewController()
        host.view.backgroundColor = .systemBackground
        let run = UIButton(type: .system)
        run.setTitle("Run diagnostics", for: .normal)
        run.addTarget(self, action: #selector(check), for: .touchUpInside)
        let share = UIButton(type: .system)
        share.setTitle("Share report", for: .normal)
        share.addTarget(self, action: #selector(send), for: .touchUpInside)
        log.isEditable = false
        log.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        log.text = (try? String(contentsOf: report, encoding: .utf8)) ?? "Ready"
        let stack = UIStackView(arrangedSubviews: [run, share, log])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        host.view.addSubview(stack)
        let safe = host.view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([stack.topAnchor.constraint(equalTo: safe.topAnchor), stack.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 12), stack.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -12), stack.bottomAnchor.constraint(equalTo: safe.bottomAnchor)])
        w.rootViewController = host
        window = w
        w.makeKeyAndVisible()
        return true
    }
    private func persist(_ s: String) -> Bool {
        log.text = s
        do { try s.write(to: report, atomically: true, encoding: .utf8); return true }
        catch { log.text += "\nSAVE FAILED: \(error)"; return false }
    }
    @objc private func check() {
        var lines = ["iOSCompat Practical Probe 0.1.0", "OS: \(UIDevice.current.systemVersion)"]
        guard persist(lines.joined(separator: "\n") + "\nSTART layout") else { return }
        let mask = layout_probe()
        lines.append("Layout mask: \(mask)/127")
        lines.append(mask == 127 ? "PASS layout" : "FAIL layout")
        guard persist(lines.joined(separator: "\n") + "\nSTART exports") else { return }
        if let h = dlopen("/usr/lib/swift/libswiftCore.dylib", RTLD_LAZY | RTLD_LOCAL) {
            for name in ["swift_initRawStructMetadata", "swift_initRawStructMetadata2", "swift_initStructMetadata", "swift_allocateGenericValueMetadata", "swift_getGenericMetadata", "swift_checkMetadataState", "swift_conformsToProtocol2", "swift_getOpaqueTypeMetadata2", "swift_getOpaqueTypeConformance2", "swift_getTypeByMangledNameInContext2", "swift_getTypeByMangledNameInContextInMetadataState2"] {
                lines.append("\(dlsym(h, name) == nil ? "ABSENT" : "PRESENT") \(name)")
            }
            dlclose(h)
        } else { lines.append("FAIL opening Swift Core") }
        guard persist(lines.joined(separator: "\n") + "\nSTART storage") else { return }
        let rows = StorageChecks.run()
        lines += rows.map { "\($0.1 ? "PASS" : "FAIL") \($0.0)" }
        lines.append("Storage: \(rows.filter { $0.1 }.count)/\(rows.count)")
        lines.append("COMPLETE")
        _ = persist(lines.joined(separator: "\n"))
    }
    @objc private func send() {
        guard FileManager.default.fileExists(atPath: report.path), let host = window?.rootViewController else { return }
        let vc = UIActivityViewController(activityItems: [report], applicationActivities: nil)
        vc.popoverPresentationController?.sourceView = host.view
        vc.popoverPresentationController?.sourceRect = CGRect(x: host.view.bounds.midX, y: host.view.bounds.midY, width: 1, height: 1)
        host.present(vc, animated: true)
    }
}
