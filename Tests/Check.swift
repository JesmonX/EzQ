import AppKit
@main @MainActor struct Check {
    static func main() async throws {
        _ = NSApplication.shared
        let q = QuitQueue()
        func launch(_ name:String) async throws -> NSRunningApplication {
            let url = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent(name+".app")
            let config = NSWorkspace.OpenConfiguration()
            config.createsNewApplicationInstance = true
            config.activates = false
            let app = try await NSWorkspace.shared.openApplication(at:url,configuration:config)
            precondition(app.bundleIdentifier == "local.gqtest."+name && app.bundleURL?.resolvingSymlinksInPath().path == url.resolvingSymlinksInPath().path)
            return app
        }
        let a = try await launch("Cancel")
        let b = try await launch("Accept")
        let tray = try await launch("Tray")
        try await Task.sleep(for:.seconds(1))
        q.refresh()
        print("Detected",q.apps.count,"fixtures",q.apps.contains(a),q.apps.contains(b))
        precondition(q.apps.contains(a) && q.apps.contains(b) && !q.apps.contains { $0.bundleIdentifier == "com.apple.finder" })
        q.start([a,b])
        try await Task.sleep(for:.seconds(2))
        print("cancel",FileManager.default.fileExists(atPath:"cancelled"),q.waiting == a,!b.isTerminated,q.summary)
        precondition(FileManager.default.fileExists(atPath:"cancelled") && q.waiting == a && !b.isTerminated)
        q.skip()
        try await Task.sleep(for:.seconds(2))
        print(q.summary)
        precondition(!a.isTerminated && b.isTerminated && q.waiting == nil)
        q.start([a])
        try await Task.sleep(for:.seconds(2))
        precondition(a.isTerminated && q.waiting == nil)
        precondition(!q.apps.contains(tray))
        q.page = .background
        precondition(q.apps.contains(tray))
        q.selected.insert(tray)
        q.page = .foreground
        precondition(q.selected.isEmpty && !q.apps.contains(tray))
        q.page = .background
        q.start([tray])
        try await Task.sleep(for:.seconds(2))
        precondition(tray.isTerminated && q.waiting == nil)
        print("PASS foreground, background, selection isolation")
    }
}
