// Signpost
// Copyright © 2026 timmelsjoch SW productions

import AppKit

// MARK: - Browser & Einstellungen

struct Browser {
    let bundleID: String
    let name: String
    let appURL: URL
    var icon: NSImage { NSWorkspace.shared.icon(forFile: appURL.path) }
}

enum Store {
    static let key = "enabledBrowsers"
    static let fallback = ["com.apple.Safari", "com.google.Chrome"]

    /// Alle installierten Apps, die http-Links öffnen können (ohne uns selbst).
    static func installed() -> [Browser] {
        let me = Bundle.main.bundleIdentifier
        var seen = Set<String>()
        var list: [Browser] = []
        for url in NSWorkspace.shared.urlsForApplications(toOpen: URL(string: "https://example.com")!) {
            guard let b = Bundle(url: url), let id = b.bundleIdentifier, id != me, !seen.contains(id) else { continue }
            seen.insert(id)
            let name = FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: "")
            list.append(Browser(bundleID: id, name: name, appURL: url))
        }
        return list
    }

    static var enabledIDs: [String] {
        get { UserDefaults.standard.stringArray(forKey: key) ?? fallback }
        set { UserDefaults.standard.set(newValue, forKey: key) }
    }

    /// Gewählte Browser in gespeicherter Reihenfolge, nur installierte.
    static func enabled() -> [Browser] {
        let all = installed()
        return enabledIDs.compactMap { id in all.first { $0.bundleID == id } }
    }
}

// MARK: - Popup

final class ChooserPanel: NSPanel {
    var onKey: ((String) -> Void)?
    override var canBecomeKey: Bool { true }
    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 { onKey?("esc"); return }
        onKey?(event.charactersIgnoringModifiers?.lowercased() ?? "")
    }
    override func resignKey() {
        super.resignKey()
        onKey?("esc") // Klick daneben = abbrechen
    }
}

// MARK: - Einstellungsfenster

final class SettingsController: NSObject, NSWindowDelegate {
    var window: NSWindow!
    var all: [Browser] = []
    var order: [String] = []        // Reihenfolge aller Zeilen
    var enabled = Set<String>()
    let stack = NSStackView()
    let defaultLabel = NSTextField(labelWithString: "")
    var onClose: (() -> Void)?

    func show() {
        all = Store.installed()
        let saved = Store.enabledIDs.filter { id in all.contains { $0.bundleID == id } }
        enabled = Set(saved)
        order = saved + all.map(\.bundleID).filter { !saved.contains($0) }

        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 380, height: 200),
                          styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.title = "Signpost – Einstellungen"
        window.delegate = self
        window.isReleasedWhenClosed = false

        let title = NSTextField(labelWithString: "Welche Browser sollen im Popup erscheinen?")
        title.font = .boldSystemFont(ofSize: 13)
        let hint = NSTextField(wrappingLabelWithString: "Mit ↑ ↓ legst du die Reihenfolge fest. Im Popup wählst du per Klick, mit 1, 2, 3 … oder dem Anfangsbuchstaben.")
        hint.font = .systemFont(ofSize: 11)
        hint.textColor = .secondaryLabelColor

        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 4

        let setDefault = NSButton(title: "Als Standardbrowser festlegen", target: self, action: #selector(makeDefault))
        defaultLabel.font = .systemFont(ofSize: 11)
        defaultLabel.textColor = .secondaryLabelColor
        let done = NSButton(title: "Fertig", target: self, action: #selector(closeWindow))
        done.keyEquivalent = "\r"
        let bottom = NSStackView(views: [setDefault, defaultLabel, NSView(), done])
        bottom.orientation = .horizontal

        let copyright = NSTextField(labelWithString: "© 2026 timmelsjoch SW productions")
        copyright.font = .systemFont(ofSize: 10)
        copyright.textColor = .tertiaryLabelColor

        let root = NSStackView(views: [title, hint, stack, bottom, copyright])
        root.orientation = .vertical
        root.alignment = .leading
        root.spacing = 12
        root.edgeInsets = NSEdgeInsets(top: 18, left: 20, bottom: 18, right: 20)
        root.translatesAutoresizingMaskIntoConstraints = false
        window.contentView = root
        NSLayoutConstraint.activate([
            root.widthAnchor.constraint(equalToConstant: 420),
            hint.widthAnchor.constraint(equalToConstant: 380),
            bottom.widthAnchor.constraint(equalToConstant: 380),
        ])

        rebuildRows()
        updateDefaultLabel()
        window.center()
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    func rebuildRows() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for (i, id) in order.enumerated() {
            guard let b = all.first(where: { $0.bundleID == id }) else { continue }
            let icon = NSImageView(image: b.icon)
            icon.imageScaling = .scaleProportionallyUpOrDown
            icon.widthAnchor.constraint(equalToConstant: 24).isActive = true
            icon.heightAnchor.constraint(equalToConstant: 24).isActive = true

            let check = NSButton(checkboxWithTitle: b.name, target: self, action: #selector(toggle(_:)))
            check.state = enabled.contains(id) ? .on : .off
            check.tag = i
            check.widthAnchor.constraint(equalToConstant: 250).isActive = true

            let up = NSButton(title: "↑", target: self, action: #selector(moveUp(_:)))
            up.tag = i; up.bezelStyle = .smallSquare; up.isEnabled = i > 0
            let down = NSButton(title: "↓", target: self, action: #selector(moveDown(_:)))
            down.tag = i; down.bezelStyle = .smallSquare; down.isEnabled = i < order.count - 1

            let row = NSStackView(views: [icon, check, up, down])
            row.orientation = .horizontal
            row.spacing = 8
            stack.addArrangedSubview(row)
        }
        if order.isEmpty {
            stack.addArrangedSubview(NSTextField(labelWithString: "Keine Browser gefunden."))
        }
    }

    func save() {
        Store.enabledIDs = order.filter { enabled.contains($0) }
    }

    @objc func toggle(_ sender: NSButton) {
        let id = order[sender.tag]
        if sender.state == .on { enabled.insert(id) } else { enabled.remove(id) }
        save()
    }
    @objc func moveUp(_ sender: NSButton) {
        let i = sender.tag; guard i > 0 else { return }
        order.swapAt(i, i - 1); save(); rebuildRows()
    }
    @objc func moveDown(_ sender: NSButton) {
        let i = sender.tag; guard i < order.count - 1 else { return }
        order.swapAt(i, i + 1); save(); rebuildRows()
    }

    func isDefault() -> Bool {
        guard let h = NSWorkspace.shared.urlForApplication(toOpen: URL(string: "https://example.com")!) else { return false }
        return Bundle(url: h)?.bundleIdentifier == Bundle.main.bundleIdentifier
    }
    func updateDefaultLabel() {
        defaultLabel.stringValue = isDefault() ? "✓ ist Standard" : "ist nicht Standard"
    }
    @objc func makeDefault() {
        let me = Bundle.main.bundleURL
        for scheme in ["http", "https"] {
            NSWorkspace.shared.setDefaultApplication(at: me, toOpenURLsWithScheme: scheme) { _ in
                DispatchQueue.main.async { self.updateDefaultLabel() }
            }
        }
    }
    @objc func closeWindow() { window.close() }
    func windowWillClose(_ notification: Notification) {
        save()
        onClose?()
    }
}

// MARK: - App

final class AppDelegate: NSObject, NSApplicationDelegate {
    var queue: [URL] = []
    var panel: ChooserPanel?
    var settings: SettingsController?
    var gotURL = false
    var choose: ((Int) -> Void)?

    func application(_ application: NSApplication, open urls: [URL]) {
        gotURL = true
        queue.append(contentsOf: urls)
        if panel == nil && settings == nil { showNext() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            if !self.gotURL { self.openSettings() }
        }
    }

    // Erneuter Doppelklick, während die App läuft
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if settings == nil && panel == nil { openSettings() }
        return false
    }

    func openSettings() {
        let s = SettingsController()
        s.onClose = { [weak self] in
            self?.settings = nil
            NSApp.setActivationPolicy(.accessory)
            if self?.queue.isEmpty == false { self?.showNext() } else { NSApp.terminate(nil) }
        }
        settings = s
        s.show()
    }

    func showNext() {
        guard !queue.isEmpty else { NSApp.terminate(nil); return }
        let url = queue.removeFirst()

        var list = Store.enabled()
        if list.isEmpty { list = Store.installed().filter { Store.fallback.contains($0.bundleID) } }
        if list.count == 1 { open(url, with: list[0].appURL); showNext(); return }
        if list.isEmpty { NSSound.beep(); showNext(); return }

        // Tastenkürzel: Anfangsbuchstabe, falls eindeutig
        let letters = list.map { String($0.name.lowercased().prefix(1)) }
        func index(for key: String) -> Int? {
            if let n = Int(key), n >= 1, n <= list.count { return n - 1 }
            let hits = letters.indices.filter { letters[$0] == key }
            return hits.count == 1 ? hits[0] : nil
        }

        let slotW: CGFloat = 96
        let w = max(CGFloat(list.count) * slotW + 20, 236), h: CGFloat = 132
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) } ?? NSScreen.main!
        var origin = NSPoint(x: mouse.x - w / 2, y: mouse.y - h / 2)
        let vf = screen.visibleFrame
        origin.x = min(max(origin.x, vf.minX + 8), vf.maxX - w - 8)
        origin.y = min(max(origin.y, vf.minY + 8), vf.maxY - h - 8)

        let p = ChooserPanel(contentRect: NSRect(origin: origin, size: NSSize(width: w, height: h)),
                             styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        p.level = .floating
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = true

        let bg = NSVisualEffectView(frame: NSRect(x: 0, y: 0, width: w, height: h))
        bg.material = .hudWindow
        bg.state = .active
        bg.wantsLayer = true
        bg.layer?.cornerRadius = 16
        bg.layer?.masksToBounds = true
        p.contentView = bg

        let host = NSTextField(labelWithString: url.host ?? url.absoluteString)
        host.font = .systemFont(ofSize: 11)
        host.textColor = .secondaryLabelColor
        host.alignment = .center
        host.lineBreakMode = .byTruncatingMiddle
        host.frame = NSRect(x: 10, y: h - 24, width: w - 20, height: 16)
        bg.addSubview(host)

        let startX = (w - CGFloat(list.count) * slotW) / 2
        for (i, b) in list.enumerated() {
            let btn = NSButton(frame: NSRect(x: startX + CGFloat(i) * slotW, y: 10, width: slotW, height: 92))
            let img = b.icon
            img.size = NSSize(width: 64, height: 64)
            btn.image = img
            btn.imagePosition = .imageAbove
            btn.title = b.name
            btn.isBordered = false
            btn.font = .systemFont(ofSize: 12, weight: .medium)
            btn.lineBreakMode = .byTruncatingTail
            btn.toolTip = "\(b.name) – Taste \(i + 1)"
            btn.tag = i
            btn.target = self
            btn.action = #selector(clicked(_:))
            bg.addSubview(btn)
        }

        var done = false
        let finish: (URL?) -> Void = { [weak self] appURL in
            guard !done else { return }
            done = true
            if let appURL { self?.open(url, with: appURL) }
            self?.panel?.orderOut(nil)
            self?.panel = nil
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { self?.showNext() }
        }
        choose = { i in finish(list[i].appURL) }
        p.onKey = { k in
            if k == "esc" { finish(nil); return }
            if let i = index(for: k) { finish(list[i].appURL) }
        }

        panel = p
        NSApp.activate(ignoringOtherApps: true)
        p.makeKeyAndOrderFront(nil)
    }

    func open(_ url: URL, with appURL: URL) {
        let cfg = NSWorkspace.OpenConfiguration()
        cfg.activates = true
        NSWorkspace.shared.open([url], withApplicationAt: appURL, configuration: cfg)
    }

    @objc func clicked(_ sender: NSButton) { choose?(sender.tag) }
}

// Einstellungen der früheren Version «BrowserWahl» einmalig übernehmen
if UserDefaults.standard.object(forKey: Store.key) == nil,
   let old = UserDefaults(suiteName: "local.browserwahl")?.stringArray(forKey: Store.key) {
    Store.enabledIDs = old
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
