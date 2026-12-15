import AppKit
@main @MainActor class Fixture:NSObject, NSApplicationDelegate {
    var count = 0
    func applicationShouldTerminate(_ sender:NSApplication) -> NSApplication.TerminateReply {
        count += 1
        if Bundle.main.bundleIdentifier == "local.gqtest.Cancel" && count == 1 {
            FileManager.default.createFile(atPath: Bundle.main.bundleURL.deletingLastPathComponent().appendingPathComponent("cancelled").path,contents:nil)
            return .terminateCancel
        }
        return .terminateNow
    }
    static func main() {
        let app = NSApplication.shared
        let delegate = Fixture()
        app.delegate = delegate
        app.setActivationPolicy(Bundle.main.bundleIdentifier == "local.gqtest.Tray" ? .accessory : .regular)
        DispatchQueue.main.asyncAfter(deadline:.now()+30){ NSApp.terminate(nil) }
        DispatchQueue.main.asyncAfter(deadline:.now()+32){ NSApp.terminate(nil) }
        withExtendedLifetime(delegate) { app.run() }
    }
}
