import AppKit

final class Controller: NSObject, NSApplicationDelegate {
    var panels = [Overlay]()
    var trail = Trail()
    var color = preference("color", fallback: 0)
    var status: NSStatusItem!
    var timer: Timer?
    var fast = false
    var enabled = true
    var awake = true
    var session = true
    var toggleItem: NSMenuItem!
    var groups = [[NSMenuItem]]()
    func applicationDidFinishLaunching(_ notification: Notification) {
        status = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        status.button?.image =
            NSImage(systemSymbolName: "cursorarrow.rays", accessibilityDescription: "鼠标拖尾")
            ?? NSImage(systemSymbolName: "cursorarrow", accessibilityDescription: "鼠标拖尾")
        status.button?.toolTip = "鼠标拖尾"
        let menu = NSMenu()
        toggleItem = menu.addItem(withTitle: "启用鼠标拖尾", action: #selector(toggle), keyEquivalent: "")
        toggleItem.target = self
        toggleItem.state = .on
        menu.addItem(.separator())
        for (i, labels) in [colors.map { $0.0 }, lengths.map { $0.0 }].enumerated() {
            let title = i == 0 ? "颜色" : "长度"
            let parent = menu.addItem(withTitle: title, action: nil, keyEquivalent: "")
            let sub = NSMenu(title: title)
            parent.submenu = sub
            groups.append([])
            for (index, label) in labels.enumerated() {
                let item = sub.addItem(
                    withTitle: label, action: #selector(selectOption(_:)), keyEquivalent: "")
                item.target = self
                item.tag = 10 * i + index
                item.state = index == (i == 0 ? color : trail.size) ? .on : .off
                groups[i].append(item)
            }
        }
        menu.addItem(.separator())
        menu.addItem(withTitle: "退出鼠标拖尾", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
            .target = NSApp
        status.menu = menu
        NotificationCenter.default.addObserver(
            self, selector: #selector(rebuild), name: NSApplication.didChangeScreenParametersNotification,
            object: nil)
        for name in [
            NSWorkspace.screensDidSleepNotification, NSWorkspace.screensDidWakeNotification,
            NSWorkspace.sessionDidResignActiveNotification, NSWorkspace.sessionDidBecomeActiveNotification,
        ] {
            NSWorkspace.shared.notificationCenter.addObserver(
                self, selector: #selector(changeState(_:)), name: name, object: nil)
        }
        rebuild()
    }
    @objc func changeState(_ n: Notification) {
        switch n.name {
        case NSWorkspace.screensDidSleepNotification: awake = false
        case NSWorkspace.screensDidWakeNotification: awake = true
        case NSWorkspace.sessionDidResignActiveNotification: session = false
        case NSWorkspace.sessionDidBecomeActiveNotification: session = true
        default: return
        }
        rebuild()
    }
    @objc func selectOption(_ item: NSMenuItem) {
        let group = item.tag / 10
        let index = item.tag % 10
        for opt in groups[group] { opt.state = opt === item ? .on : .off }
        if group == 0 {
            color = index
            defaults.set(index, forKey: "color")
        } else {
            trail.size = index
            defaults.set(index, forKey: "length")
        }
        if !enabled { toggle() }
    }
    @objc func toggle() {
        enabled.toggle()
        toggleItem.state = enabled ? .on : .off
        status.button?.appearsDisabled = !enabled
        rebuild()
    }
    @objc func rebuild() {
        timer?.invalidate()
        timer = nil
        panels.forEach { $0.close() }
        panels.removeAll()
        trail.samples.removeAll()
        guard enabled && awake && session else { return }
        panels = NSScreen.screens.map { Overlay(screen: $0) }
        panels.forEach { $0.orderFrontRegardless() }
        setRate(false)
        tick()
    }

    // Use a slower timer once the last visible segment has faded.
    func setRate(_ active: Bool) {
        if timer != nil && fast == active { return }
        timer?.invalidate()
        fast = active
        let fps =
            active ? min(120, max(60, NSScreen.screens.map { $0.maximumFramesPerSecond }.max() ?? 60)) : 24
        let next = Timer(
            timeInterval: 1 / Double(fps), target: self, selector: #selector(tick), userInfo: nil,
            repeats: true)
        next.tolerance = active ? 0.001 : 0.006
        RunLoop.main.add(next, forMode: .common)
        timer = next
    }
    @objc func tick() {
        let strokes = trail.update(NSEvent.mouseLocation, now: ProcessInfo.processInfo.systemUptime)
        if !fast && strokes.isEmpty { return }
        var rect = CGRect.null
        for s in strokes {
            for pt in [s.a, s.b] { rect = rect.union(CGRect(origin: pt, size: CGSize(width: 1, height: 1))) }
        }
        if !rect.isNull { rect = rect.insetBy(dx: -7, dy: -7).integral }
        for panel in panels { panel.canvas.refresh(strokes, boundsOnScreen: rect, ink: colors[color].1) }
        setRate(!strokes.isEmpty)
    }
}
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
if CommandLine.arguments.contains("--check") {
    for size in 0...2 {
        var t = Trail()
        t.size = size
        var data = [Stroke]()
        for i in 0...60 { data = t.update(CGPoint(x: i * 10, y: 50), now: Double(i) / 240) }
        precondition(!data.isEmpty && data[0].a.x == 600)
        precondition(data.last!.b.x >= 600 - lengths[size].2)
        let bitmap = CGContext(
            data: nil, width: 640, height: 100, bitsPerComponent: 8, bytesPerRow: 640 * 4,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        drawStrokes(data, in: bitmap, color: colors[size].1)
        precondition(bitmap.data!.assumingMemoryBound(to: UInt8.self)[4 * (50 * 640 + 591) + 3] > 150)
        for i in 1...70 { data = t.update(CGPoint(x: 600, y: 50), now: 0.25 + Double(i) / 100) }
        precondition(data.isEmpty)
        print("PASS", lengths[size].0)
    }
    var jump = Trail()
    _ = jump.update(.zero, now: 0)
    precondition(jump.update(CGPoint(x: 1200, y: 0), now: 0.01).isEmpty)
    print("PASS pointer warp")
    precondition(!NSScreen.screens.isEmpty, "Run this check from a macOS desktop session")
    for screen in NSScreen.screens {
        let w = Overlay(screen: screen)
        precondition(w.ignoresMouseEvents && !w.canBecomeKey && w.frame == screen.frame)
        print("PASS panel", w.frame)
        w.close()
    }
    exit(0)
}
let controller = Controller()
app.delegate = controller
app.run()
