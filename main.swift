import SwiftUI
import AppKit
import ServiceManagement

struct LoginControl: View {
    @State private var status = SMAppService.mainApp.status
    @State private var problem = ""

    private func setLogin(_ enabled: Bool) {
        problem = ""
        do {
            if enabled { try SMAppService.mainApp.register() }
            else { try SMAppService.mainApp.unregister() }
        } catch {
            problem = error.localizedDescription
        }
        status = SMAppService.mainApp.status
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Toggle("登录时启动 EzQ", isOn: Binding(
                    get: { status == .enabled || status == .requiresApproval },
                    set: { value in setLogin(value) }
                )).toggleStyle(.switch).controlSize(.small)
                Spacer()
                if status == .requiresApproval || !problem.isEmpty {
                    Button("前往系统设置") { SMAppService.openSystemSettingsLoginItems() }
                        .controlSize(.small)
                }
            }
            if status == .requiresApproval {
                Text("尚未生效，请在系统设置的登录项中允许 EzQ。").font(.caption)
            }
            if !problem.isEmpty {
                Text(problem).font(.caption).foregroundStyle(.red).lineLimit(2).help(problem)
            }
        }
        .onAppear { status = SMAppService.mainApp.status }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            status = SMAppService.mainApp.status
        }
    }
}


struct Panel: View {
    @ObservedObject var q: QuitQueue
    @State private var query = ""
    @State private var targets = [NSRunningApplication]()
    @State private var confirming = false
    private var visible: [NSRunningApplication] {
        q.apps.filter { query.isEmpty || q.name($0).localizedCaseInsensitiveContains(query) }
    }
    private var busy: Bool { q.waiting != nil }
    private var appList: some View {
        List(confirming ? targets : visible, id: \.self) { app in
            Button {
                if !q.selected.insert(app).inserted { q.selected.remove(app) }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: q.selected.contains(app) ? "checkmark.square.fill" : "square")
                        .font(.title3).foregroundStyle(q.selected.contains(app) ? Color.accentColor : Color.secondary)
                    Image(nsImage: app.icon ?? NSImage()).resizable().frame(width: 24,height: 24)
                    Text(q.name(app)).lineLimit(1).font(.body.weight(.medium))
                    Spacer()
                    if app == q.waiting { Text("等待退出").foregroundStyle(.orange) }
                    else if app.isHidden { Text("已隐藏").foregroundStyle(.secondary) }
                }.padding(.vertical,3).contentShape(Rectangle())
            }.buttonStyle(.plain).disabled(busy || confirming)
                .help("\(app.bundleURL?.path ?? q.name(app)) · PID \(app.processIdentifier)")
                .accessibilityValue(q.selected.contains(app) ? "已选" : "未选")
        }.listStyle(.inset(alternatesRowBackgrounds: true))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay { if !confirming && visible.isEmpty { Text("没有匹配的应用").foregroundStyle(.secondary) } }
    }

    @ViewBuilder private var actions: some View {
        if confirming {
            Text("确认退出列表中的 \(targets.count) 个应用？").bold()
            Text(q.page == .background ? "退出后台应用可能中断同步、网络连接或远程访问。" : "请先保存重要内容。是否提示保存由各应用决定。").font(.caption).foregroundStyle(.secondary)
            HStack {
                Spacer()
                Button("返回") { confirming = false }
                Button("确认退出") {
                    confirming = false
                    query = ""
                    q.start(targets)
                }.buttonStyle(.borderedProminent)
            }
        } else if let app = q.waiting {
            Text("正在等待 \(q.name(app)) 退出").bold()
            Text("请到该应用处理保存提示。如果已取消退出，可跳过或停止。已发出的请求无法撤回。")
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            HStack {
                Button("查看应用") { app.activate(options: []) }
                Spacer()
                Button("跳过并继续") { q.skip() }
                Button("停止队列") { q.stop() }
            }
        } else {
            if !q.summary.isEmpty {
                Text(q.summary).textSelection(.enabled).lineLimit(3).help(q.summary)
            }
            HStack {
                VStack(alignment:.leading,spacing:4) {
                    Text("已选 \(q.selected.count) 个应用").bold()
                    Text(q.page == .background ? "仅列出独立的后台应用。" : "逐个正常退出，不强制关闭。").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Button("退出所选应用…") {
                    targets = q.apps.filter { q.selected.contains($0) }
                    confirming = true
                }.buttonStyle(.borderedProminent).disabled(q.selected.isEmpty)
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("EzQ").font(.headline)
                Text("\(q.apps.count) 个应用").foregroundStyle(.secondary)
                Spacer()
                Button("退出 EzQ") { NSApp.terminate(nil) }.buttonStyle(.plain).foregroundStyle(.secondary).disabled(busy)
                Button { q.refresh() } label: { Image(systemName: "arrow.clockwise") }
                    .help("刷新列表").keyboardShortcut("r")
            }
            Picker("应用类型", selection: $q.page) {
                ForEach(QuitQueue.Page.allCases, id: \.self) { page in
                    Text(page.rawValue).tag(page)
                }
            }.pickerStyle(.segmented).labelsHidden().disabled(busy || confirming)
                .onChange(of: q.page) { query = "" }
            HStack {
                TextField("搜索应用", text: $query).textFieldStyle(.roundedBorder)
                Button(query.isEmpty ? "全选" : "全选搜索结果") { q.selected.formUnion(visible) }
                Button("清空选择") { q.selected.removeAll() }.disabled(q.selected.isEmpty)
            }.disabled(busy || confirming)
            appList
            actions
            Divider()
            LoginControl()
        }.padding(14).frame(width: 354, height: 542)
        .onAppear { q.refresh() }
        .onReceive(Timer.publish(every: 2, on: .main, in: .common).autoconnect()) { _ in
            if !confirming { q.refresh() }
        }
        .onDisappear { confirming = false }
    }
}

@MainActor final class Delegate: NSObject, NSApplicationDelegate {
    private var item: NSStatusItem!
    private let popover = NSPopover()
    private let queue = QuitQueue()

    func applicationDidFinishLaunching(_ notification: Notification) {
        item = NSStatusBar.system.statusItem(withLength: 26)
        guard let button = item.button else { return }
        button.image = menuIcon()
        button.image?.isTemplate = true
        button.toolTip = "EzQ · 批量退出应用"
        button.target = self
        button.action = #selector(toggle)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: Panel(q: queue))
        popover.contentSize = NSSize(width: 354, height: 542)
    }

    @objc private func toggle() {
        if popover.isShown { popover.performClose(nil) }
        else { show() }
    }

    private func show() {
        guard let button = item?.button else { return }
        queue.refresh()
        NSApp.activate(ignoringOtherApps: true)
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        show()
        return false
    }
}
let application = NSApplication.shared
let delegate = Delegate()
application.delegate = delegate
application.setActivationPolicy(.accessory)
let bar = NSMenu()
let appMenu = NSMenu()
appMenu.addItem(withTitle:"退出 EzQ",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q")
bar.addItem(withTitle:"EzQ",action:nil,keyEquivalent:"").submenu = appMenu
let edit = NSMenu(title:"编辑")
for (title,action,key) in [("剪切","cut:","x"),("复制","copy:","c"),("粘贴","paste:","v"),("全选","selectAll:","a")] {
    edit.addItem(withTitle:title,action:Selector((action)),keyEquivalent:key)
}
bar.addItem(withTitle:"编辑",action:nil,keyEquivalent:"").submenu = edit
application.mainMenu = bar
application.run()
