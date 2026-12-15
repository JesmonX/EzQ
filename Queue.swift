import AppKit
import Combine

@MainActor
final class QuitQueue: ObservableObject {
    typealias App = NSRunningApplication
    @Published var apps = [App]()
    @Published var selected = Set<App>()
    @Published var waiting: App?
    @Published var summary = ""
    private var pending = [App]()
    private var done = 0
    private var skipped = [String]()
    private var failed = [String]()
    private var timer: Timer?

    enum Page: String, CaseIterable {
        case foreground = "前台应用"
        case background = "后台应用"
    }
    @Published var page: Page = .foreground {
        didSet {
            if page != oldValue {
                selected.removeAll()
                summary = ""
                refresh()
            }
        }
    }

    func category(_ app: App) -> Page? {
        guard !app.isTerminated, app.processIdentifier != App.current.processIdentifier,
              app.bundleIdentifier != "com.apple.finder",
              app.bundleIdentifier != App.current.bundleIdentifier else { return nil }
        if app.activationPolicy == .regular { return .foreground }
        guard app.activationPolicy == .accessory,
              let url = app.bundleURL?.resolvingSymlinksInPath(),
              url.pathExtension.lowercased() == "app",
              !(app.bundleIdentifier ?? "").hasPrefix("com.apple."),
              !url.path.hasPrefix("/System/"), !url.path.hasPrefix("/Library/"),
              !url.path.hasPrefix(NSHomeDirectory() + "/Library/"),
              !url.pathComponents.contains(where: { $0.hasPrefix(".") || $0 == "Contents" }),
              !url.deletingLastPathComponent().pathComponents.contains(where: { $0.lowercased().hasSuffix(".app") })
        else { return nil }
        return .background
    }

    func eligible(_ app: App) -> Bool { category(app) == page }

    func refresh() {
        let list = NSWorkspace.shared.runningApplications.filter { eligible($0) }
            .sorted { name($0).localizedStandardCompare(name($1)) == .orderedAscending }
        if list != apps { apps = list }
        if !selected.isSubset(of: list) { selected.formIntersection(list) }
    }

    func name(_ app: App) -> String { app.localizedName ?? "PID \(app.processIdentifier)" }
    func start(_ targets: [App]) {
        guard waiting == nil, !targets.isEmpty else { return }
        pending = targets
        selected.removeAll()
        done = 0
        failed = []
        skipped = []
        summary = ""
        advance()
    }

    private func advance() {
        timer?.invalidate()
        timer = nil
        waiting = nil
        while !pending.isEmpty {
            let target = pending.removeFirst()
            if target.isTerminated { done += 1; continue }
            guard eligible(target), target.terminate() else {
                failed.append(name(target))
                continue
            }
            waiting = target
            timer = Timer.scheduledTimer(withTimeInterval: 0.4, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self, self.waiting?.isTerminated == true else { return }
                    self.done += 1
                    self.advance()
                }
            }
            return
        }
        refresh()
        summary = "已退出 \(done) 个应用"
        if !skipped.isEmpty { summary += "　已跳过 " + skipped.joined(separator: "、") }
        if !failed.isEmpty { summary += "　请求未发出 " + failed.joined(separator: "、") }
    }

    func skip() {
        guard let app = waiting else { return }
        skipped.append(name(app))
        advance()
    }

    func stop() {
        guard let app = waiting else { return }
        pending = []
        advance()
        summary += "　队列已停止，发给 \(name(app)) 的请求无法撤回。"
    }
}
