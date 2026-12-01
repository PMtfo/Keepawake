import AppKit

final class KeepAwakeApp: NSObject, NSApplicationDelegate {
    private let session = WakeSession()
    private var statusItem: NSStatusItem?
    private weak var menuStatus: NSMenuItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        if let bundleID = Bundle.main.bundleIdentifier {
            let current = ProcessInfo.processInfo.processIdentifier
            if NSRunningApplication.runningApplications(withBundleIdentifier: bundleID)
                .contains(where: { $0.processIdentifier != current && !$0.isTerminated }) {
                NSApp.terminate(nil)
                return
            }
        }

        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem = item
        if let button = item.button {
            button.target = self
            button.action = #selector(handleStatusClick(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            button.setAccessibilityLabel("KeepAwake 防休眠")
        }
        session.onChange = { [weak self] in self?.refreshStatus() }
        refreshStatus()
    }

    func applicationWillTerminate(_ notification: Notification) {
        session.stop()
    }

    @objc private func handleStatusClick(_ button: NSStatusBarButton) {
        if NSApp.currentEvent?.type == .rightMouseUp {
            showMenu(from: button)
        } else {
            toggleWake()
        }
    }

    private var statusText: String {
        guard session.isAwake else { return "⬜ 当前允许正常休眠" }
        if let remaining = session.remainingTime {
            return "✅ 保持唤醒中  剩余 \(remaining)"
        }
        return "✅ 保持唤醒中（无限期）"
    }

    private func refreshStatus() {
        let remaining = session.isAwake ? session.remainingTime : nil
        statusItem?.button?.title = remaining.map { "☕ \($0)" } ?? "☕"
        statusItem?.button?.toolTip = session.isAwake
            ? "KeepAwake · 正在阻止休眠，点击关闭"
            : "KeepAwake · 点击开启防休眠"
        menuStatus?.title = statusText
    }

    private func showMenu(from button: NSStatusBarButton) {
        let menu = NSMenu()
        menu.autoenablesItems = false
        let status = NSMenuItem(title: statusText, action: nil, keyEquivalent: "")
        status.isEnabled = false
        menu.addItem(status)
        menuStatus = status

        let note = NSMenuItem(title: "⚡ 合盖防休眠需接电源", action: nil, keyEquivalent: "")
        note.isEnabled = false
        menu.addItem(note)
        menu.addItem(.separator())
        addAction(menu, title: session.isAwake ? "关闭防休眠" : "无限期防休眠", action: #selector(toggleWake))
        addAction(menu, title: "定时防休眠…", action: #selector(chooseDuration))
        menu.addItem(.separator())
        addAction(menu, title: "退出 KeepAwake", action: #selector(quit), key: "q")
        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: button.bounds.minY), in: button)
        menuStatus = nil
    }

    private func addAction(_ menu: NSMenu, title: String, action: Selector, key: String = "") {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
        item.target = self
        menu.addItem(item)
    }

    @objc private func toggleWake() {
        if session.isAwake {
            session.stop()
        } else {
            startWake()
        }
    }

    @objc private func chooseDuration() {
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 210, height: 26))
        field.placeholderString = "小时，例如 1.5"
        field.setAccessibilityLabel("防休眠时长（小时）")
        let alert = NSAlert()
        alert.messageText = "设置防休眠时长"
        alert.informativeText = "支持小数，例如 1.5 表示 1 小时 30 分钟。"
        alert.accessoryView = field
        alert.addButton(withTitle: "开始")
        alert.addButton(withTitle: "取消")
        NSApp.activate(ignoringOtherApps: true)
        alert.window.initialFirstResponder = field

        while alert.runModal() == .alertFirstButtonReturn {
            if let seconds = WakeDuration.seconds(from: field.stringValue) {
                startWake(seconds: seconds)
                return
            }
            alert.informativeText = "请输入大于 0 且不超过 99 的小时数。"
        }
    }

    private func startWake(seconds: Int? = nil) {
        do {
            try session.start(seconds: seconds)
        } catch {
            let alert = NSAlert()
            alert.messageText = "无法开启防休眠"
            alert.informativeText = error.localizedDescription
            NSApp.activate(ignoringOtherApps: true)
            alert.runModal()
        }
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}

let app = NSApplication.shared
let delegate = KeepAwakeApp()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
