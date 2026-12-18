import AppKit

final class OverlayWindow: NSWindow {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

final class MenuSliderView: NSView {
    private let titleLabel: NSTextField
    private let valueLabel: NSTextField
    let slider: NSSlider
    private let formatter: (Double) -> String
    private let onValueChanged: (Double) -> Void

    init(
        title: String,
        min: Double,
        max: Double,
        initial: Double,
        formatter: @escaping (Double) -> String = { "\(Int(round($0 * 100)))%" },
        onValueChanged: @escaping (Double) -> Void
    ) {
        self.formatter = formatter
        self.onValueChanged = onValueChanged
        self.titleLabel = NSTextField(labelWithString: title)
        self.valueLabel = NSTextField(labelWithString: "")
        self.slider = NSSlider(value: initial, minValue: min, maxValue: max, target: nil, action: nil)

        super.init(frame: NSRect(x: 0, y: 0, width: 268, height: 44))

        titleLabel.font = NSFont.systemFont(ofSize: 12, weight: .medium)
        titleLabel.textColor = .labelColor
        titleLabel.frame = NSRect(x: 16, y: 23, width: 166, height: 16)
        addSubview(titleLabel)

        valueLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .semibold)
        valueLabel.textColor = .secondaryLabelColor
        valueLabel.alignment = .right
        valueLabel.frame = NSRect(x: 184, y: 23, width: 68, height: 16)
        addSubview(valueLabel)

        slider.isContinuous = true
        slider.target = self
        slider.action = #selector(sliderMoved)
        slider.frame = NSRect(x: 16, y: 3, width: 236, height: 18)
        addSubview(slider)

        update(value: initial, enabled: true, overrideText: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func update(value: Double, enabled: Bool, overrideText: String?) {
        slider.doubleValue = value
        slider.isEnabled = enabled
        valueLabel.stringValue = overrideText ?? formatter(value)
    }

    @objc private func sliderMoved() {
        let val = slider.doubleValue
        valueLabel.stringValue = formatter(val)
        onValueChanged(val)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let settings = AppSettings.shared
    private var window: OverlayWindow!
    private var sutraView: SutraScrollView!
    private var statusItem: NSStatusItem!
    private var settingsController: SettingsWindowController?
    private var isApplyingProgrammaticFrame = false
    private var wasDraggable = false

    private var pauseItem: NSMenuItem!
    private var topRightItem: NSMenuItem!
    private var bottomRightItem: NSMenuItem!
    private var dragItem: NSMenuItem!
    private var scriptureItems: [NSMenuItem] = []
    private var backgroundItems: [NSMenuItem] = []
    private var auraItems: [NSMenuItem] = []
    private var fontItems: [NSMenuItem] = []

    private var sizeMenuSlider: MenuSliderView!
    private var fontSizeMenuSlider: MenuSliderView!
    private var buddhaMenuSlider: MenuSliderView!
    private var textMenuSlider: MenuSliderView!
    private var backdropMenuSlider: MenuSliderView!

    private static let ipcNotificationName = Notification.Name("local.screenview.chudaibicorner.ipc")

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        setupHiddenEditMenu()
        setupOverlayWindow()
        setupStatusBarMenu()
        syncMenuAndWindow()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleScreenChange),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleSettingsChanged),
            name: AppSettings.didChangeNotification,
            object: nil
        )
        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(handleIPCNotification(_:)),
            name: Self.ipcNotificationName,
            object: nil
        )

        if CommandLine.arguments.contains("--show-settings") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                self?.openSettingsWindow()
            }
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        openSettingsWindow()
        return true
    }

    private func setupHiddenEditMenu() {
        // Enables Cmd+C / Cmd+V / Cmd+X / Cmd+A inside the custom scripture text box
        let mainMenu = NSMenu()
        let editMenuItem = NSMenuItem()
        let editMenu = NSMenu(title: "Edit")
        editMenu.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        editMenu.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editMenuItem.submenu = editMenu
        mainMenu.addItem(editMenuItem)
        NSApp.mainMenu = mainMenu
    }

    private func setupOverlayWindow() {
        let initialFrame = desiredWindowFrame(forLaunch: true)
        window = OverlayWindow(
            contentRect: initialFrame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )

        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.level = .statusBar
        window.collectionBehavior = [
            .canJoinAllSpaces,
            .stationary,
            .ignoresCycle,
            .fullScreenAuxiliary
        ]
        window.hidesOnDeactivate = false
        window.ignoresMouseEvents = !settings.isDraggable
        window.isMovableByWindowBackground = settings.isDraggable
        window.title = "ChuDaiBiCorner"

        sutraView = SutraScrollView(frame: NSRect(x: 0, y: 0, width: initialFrame.width, height: initialFrame.height))
        sutraView.autoresizingMask = [.width, .height]
        window.contentView = sutraView

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleWindowDidMove),
            name: NSWindow.didMoveNotification,
            object: window
        )

        window.orderFrontRegardless()
    }

    private func setWindowFrameProgrammatically(_ frame: NSRect) {
        isApplyingProgrammaticFrame = true
        window.setFrame(frame, display: true, animate: false)
        isApplyingProgrammaticFrame = false
    }

    @objc private func handleWindowDidMove() {
        guard !isApplyingProgrammaticFrame, window != nil else { return }
        settings.saveCustomOrigin(x: Double(window.frame.origin.x), y: Double(window.frame.origin.y))
    }

    private func targetFrame(for corner: ScreenCorner) -> NSRect {
        let screen = NSScreen.main ?? NSScreen.screens.first
        let visible = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)

        let w = CGFloat(settings.windowWidth)
        let h = CGFloat(settings.windowHeight)
        let marginRight: CGFloat = 16
        let x = visible.maxX - w - marginRight
        let y: CGFloat
        switch corner {
        case .topRight:
            y = visible.maxY - h - 10
        case .bottomRight:
            y = visible.minY + 14
        }
        return NSRect(x: x, y: y, width: w, height: h)
    }

    private func clampFrameToVisibleScreen(_ rect: NSRect) -> NSRect {
        let matchingScreen = NSScreen.screens.first { $0.frame.intersects(rect) }
            ?? window?.screen
            ?? NSScreen.main
            ?? NSScreen.screens.first
        guard let visible = matchingScreen?.visibleFrame else { return rect }
        let clampedX = min(max(visible.minX, rect.origin.x), max(visible.minX, visible.maxX - rect.width))
        let clampedY = min(max(visible.minY, rect.origin.y), max(visible.minY, visible.maxY - rect.height))
        return NSRect(x: clampedX, y: clampedY, width: rect.width, height: rect.height)
    }

    private func desiredWindowFrame(forLaunch: Bool = false) -> NSRect {
        let newW = CGFloat(settings.windowWidth)
        let newH = CGFloat(settings.windowHeight)

        if settings.useCustomPosition {
            if !forLaunch, let win = window,
               (abs(win.frame.width - newW) > 0.5 || abs(win.frame.height - newH) > 0.5) {
                // Keep widget centered around its custom position while resizing via sliders
                let raw = NSRect(
                    x: round(win.frame.midX - newW * 0.5),
                    y: round(win.frame.midY - newH * 0.5),
                    width: newW,
                    height: newH
                )
                let clamped = clampFrameToVisibleScreen(raw)
                settings.saveCustomOrigin(x: Double(clamped.origin.x), y: Double(clamped.origin.y), notifyIfFirst: false)
                return clamped
            } else {
                let raw = NSRect(
                    x: CGFloat(settings.customOriginX),
                    y: CGFloat(settings.customOriginY),
                    width: newW,
                    height: newH
                )
                return clampFrameToVisibleScreen(raw)
            }
        }

        return targetFrame(for: settings.corner)
    }

    @objc private func handleScreenChange() {
        setWindowFrameProgrammatically(desiredWindowFrame())
    }

    private func setupStatusBarMenu() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.title = "☸"
            button.toolTip = "Kinh Phật — Góc Màn Hình"
        }

        let menu = NSMenu()

        let settingsItem = NSMenuItem(title: "⚙️ Mở Bảng Cài Đặt...", action: #selector(openSettingsWindow), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)
        menu.addItem(.separator())

        // Scripture submenu
        let scriptureMenu = NSMenu()
        for kind in ScriptureKind.allCases {
            let item = NSMenuItem(title: kind.displayName, action: #selector(selectScripture(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = kind.rawValue
            scriptureItems.append(item)
            scriptureMenu.addItem(item)
        }
        let scriptureRoot = NSMenuItem(title: "📖 Loại Kinh / Chú", action: nil, keyEquivalent: "")
        scriptureRoot.submenu = scriptureMenu
        menu.addItem(scriptureRoot)

        // Buddha Background submenu
        let bgMenu = NSMenu()
        for bg in BuddhaBackgroundKind.allCases {
            let item = NSMenuItem(title: bg.displayName, action: #selector(selectBackground(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = bg.rawValue
            backgroundItems.append(item)
            bgMenu.addItem(item)
        }
        bgMenu.addItem(.separator())
        let pickImgItem = NSMenuItem(title: "Chọn ảnh từ máy...", action: #selector(pickCustomBackgroundFromMenu), keyEquivalent: "")
        pickImgItem.target = self
        bgMenu.addItem(pickImgItem)

        let bgRoot = NSMenuItem(title: "🪷 Hình nền Phật", action: nil, keyEquivalent: "")
        bgRoot.submenu = bgMenu
        menu.addItem(bgRoot)

        // Aura color submenu
        let auraMenu = NSMenu()
        for style in AuraColorStyle.allCases {
            let item = NSMenuItem(title: style.displayName, action: #selector(selectAuraStyle(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = style.rawValue
            auraItems.append(item)
            auraMenu.addItem(item)
        }
        let auraRoot = NSMenuItem(title: "✨ Màu quầng nền", action: nil, keyEquivalent: "")
        auraRoot.submenu = auraMenu
        menu.addItem(auraRoot)

        menu.addItem(.separator())

        // Inline Live Size & Opacity Sliders inside Menu Bar dropdown
        sizeMenuSlider = MenuSliderView(
            title: "Kích thước Khung",
            min: 0.60,
            max: 1.75,
            initial: settings.frameScale,
            formatter: { val in
                let w = Int(round(AppSettings.defaultWindowWidth * val))
                let h = Int(round(AppSettings.defaultWindowHeight * val))
                return "\(w)×\(h)"
            }
        ) { [weak self] val in
            self?.settings.setProportionalScale(val)
        }
        let sizeSliderItem = NSMenuItem()
        sizeSliderItem.view = sizeMenuSlider
        menu.addItem(sizeSliderItem)

        fontSizeMenuSlider = MenuSliderView(
            title: "Cỡ chữ Kinh",
            min: 14.0,
            max: 42.0,
            initial: settings.fontSize,
            formatter: { "\(Int(round($0))) pt" }
        ) { [weak self] val in
            self?.settings.fontSize = val
        }
        let fontSizeSliderItem = NSMenuItem()
        fontSizeSliderItem.view = fontSizeMenuSlider
        menu.addItem(fontSizeSliderItem)

        menu.addItem(.separator())

        buddhaMenuSlider = MenuSliderView(title: "Độ đậm Hình Phật", min: 0.0, max: 1.0, initial: settings.buddhaOpacity) { [weak self] val in
            self?.settings.buddhaOpacity = val
        }
        let buddhaSliderItem = NSMenuItem()
        buddhaSliderItem.view = buddhaMenuSlider
        menu.addItem(buddhaSliderItem)

        textMenuSlider = MenuSliderView(title: "Độ đậm Chữ Kinh", min: 0.15, max: 1.0, initial: settings.textOpacity) { [weak self] val in
            self?.settings.textOpacity = val
        }
        let textSliderItem = NSMenuItem()
        textSliderItem.view = textMenuSlider
        menu.addItem(textSliderItem)

        backdropMenuSlider = MenuSliderView(title: "Độ đậm Quầng Nền", min: 0.0, max: 1.0, initial: settings.backdropOpacity) { [weak self] val in
            self?.settings.backdropOpacity = val
        }
        let backdropSliderItem = NSMenuItem()
        backdropSliderItem.view = backdropMenuSlider
        menu.addItem(backdropSliderItem)

        menu.addItem(.separator())

        pauseItem = NSMenuItem(title: "Tạm dừng chạy chữ", action: #selector(togglePause), keyEquivalent: "p")
        pauseItem.target = self
        menu.addItem(pauseItem)

        // Font submenu
        let fontMenu = NSMenu()
        for style in CalligraphyFontStyle.allCases {
            let item = NSMenuItem(title: style.displayName, action: #selector(selectFont(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = style.rawValue
            fontItems.append(item)
            fontMenu.addItem(item)
        }
        let fontRoot = NSMenuItem(title: "Kiểu chữ Nho / Thư pháp", action: nil, keyEquivalent: "")
        fontRoot.submenu = fontMenu
        menu.addItem(fontRoot)

        // Corner selection
        topRightItem = NSMenuItem(title: "Góc trên bên phải", action: #selector(selectTopRight), keyEquivalent: "")
        topRightItem.target = self
        menu.addItem(topRightItem)

        bottomRightItem = NSMenuItem(title: "Góc dưới bên phải", action: #selector(selectBottomRight), keyEquivalent: "")
        bottomRightItem.target = self
        menu.addItem(bottomRightItem)

        dragItem = NSMenuItem(title: "Cho phép kéo di chuyển", action: #selector(toggleDrag), keyEquivalent: "")
        dragItem.target = self
        menu.addItem(dragItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "Thoát", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    @objc private func handleSettingsChanged(_ notification: Notification) {
        syncMenuAndWindow()
    }

    private func syncMenuAndWindow() {
        pauseItem.title = settings.isPaused ? "Tiếp tục chạy chữ" : "Tạm dừng chạy chữ"

        for item in scriptureItems {
            let raw = item.representedObject as? String
            item.state = (raw == settings.scripture.rawValue) ? .on : .off
        }
        for item in backgroundItems {
            let raw = item.representedObject as? String
            item.state = (raw == settings.background.rawValue) ? .on : .off
        }
        for item in auraItems {
            let raw = item.representedObject as? String
            item.state = (raw == settings.auraStyle.rawValue) ? .on : .off
        }
        for item in fontItems {
            let raw = item.representedObject as? String
            item.state = (raw == settings.fontStyle.rawValue) ? .on : .off
        }

        let dimText = "\(Int(round(settings.windowWidth)))×\(Int(round(settings.windowHeight)))"
        sizeMenuSlider.update(value: settings.frameScale, enabled: true, overrideText: dimText)
        fontSizeMenuSlider.update(value: settings.fontSize, enabled: true, overrideText: "\(Int(round(settings.fontSize))) pt")

        let noBg = (settings.background == .none)
        buddhaMenuSlider.update(value: settings.buddhaOpacity, enabled: !noBg, overrideText: noBg ? "Đang tắt" : nil)
        textMenuSlider.update(value: settings.textOpacity, enabled: true, overrideText: nil)
        backdropMenuSlider.update(value: settings.backdropOpacity, enabled: true, overrideText: nil)

        // If user just unchecked "Cho phép kéo di chuyển" after dragging, ensure current position is preserved
        if wasDraggable && !settings.isDraggable {
            let preset = targetFrame(for: settings.corner)
            if abs(window.frame.origin.x - preset.origin.x) > 1.0 || abs(window.frame.origin.y - preset.origin.y) > 1.0 {
                settings.saveCustomOrigin(x: Double(window.frame.origin.x), y: Double(window.frame.origin.y), notifyIfFirst: false)
            }
        }
        wasDraggable = settings.isDraggable

        if settings.useCustomPosition {
            topRightItem.state = .off
            bottomRightItem.state = .off
        } else {
            topRightItem.state = (settings.corner == .topRight) ? .on : .off
            bottomRightItem.state = (settings.corner == .bottomRight) ? .on : .off
        }
        dragItem.state = settings.isDraggable ? .on : .off

        window.ignoresMouseEvents = !settings.isDraggable
        window.isMovableByWindowBackground = settings.isDraggable

        let desired = desiredWindowFrame()
        if abs(window.frame.origin.x - desired.origin.x) > 0.5 ||
           abs(window.frame.origin.y - desired.origin.y) > 0.5 ||
           abs(window.frame.width - desired.width) > 0.5 ||
           abs(window.frame.height - desired.height) > 0.5 {
            setWindowFrameProgrammatically(desired)
        }
    }

    @objc func openSettingsWindow() {
        if settingsController == nil {
            settingsController = SettingsWindowController()
        }
        settingsController?.showAndActivate()
    }

    @objc private func selectScripture(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let kind = ScriptureKind(rawValue: raw) else { return }
        settings.scripture = kind
        if kind == .custom {
            openSettingsWindow()
        }
    }

    @objc private func selectBackground(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let bg = BuddhaBackgroundKind(rawValue: raw) else { return }
        if bg == .customImage && settings.customBackgroundPath.isEmpty {
            pickCustomBackgroundFromMenu()
            return
        }
        settings.background = bg
    }

    @objc private func pickCustomBackgroundFromMenu() {
        if settingsController == nil {
            settingsController = SettingsWindowController()
        }
        settingsController?.pickCustomBackgroundImage()
    }

    @objc private func selectAuraStyle(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let style = AuraColorStyle(rawValue: raw) else { return }
        settings.auraStyle = style
    }

    @objc private func togglePause() {
        settings.isPaused.toggle()
    }

    @objc private func selectTopRight() {
        settings.selectPresetCorner(.topRight)
    }

    @objc private func selectBottomRight() {
        settings.selectPresetCorner(.bottomRight)
    }

    @objc private func toggleDrag() {
        settings.isDraggable.toggle()
    }

    @objc private func selectFont(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let style = CalligraphyFontStyle(rawValue: raw) else { return }
        settings.fontStyle = style
    }

    @objc private func handleIPCNotification(_ notification: Notification) {
        guard let cmd = notification.object as? String else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            if cmd == "showSettings" {
                self.openSettingsWindow()
            } else if cmd == "closeSettings" {
                self.settingsController?.window?.orderOut(nil)
            } else if cmd == "resetDefaults" {
                self.settings.resetToDefaults()
            } else if cmd.hasPrefix("simulateDrag:") {
                var targetX = Double(self.window.frame.origin.x)
                var targetY = Double(self.window.frame.origin.y)
                for pair in String(cmd.dropFirst("simulateDrag:".count)).split(separator: ";") {
                    let parts = pair.split(separator: "=", maxSplits: 1)
                    guard parts.count == 2 else { continue }
                    if parts[0] == "x", let d = Double(parts[1]) { targetX = d }
                    if parts[0] == "y", let d = Double(parts[1]) { targetY = d }
                }
                // Move without programmatic flag so didMoveNotification handles it like a real drag
                self.window.setFrameOrigin(NSPoint(x: targetX, y: targetY))
            } else if cmd.hasPrefix("selectCorner:") {
                let raw = String(cmd.dropFirst("selectCorner:".count))
                if let c = ScreenCorner(rawValue: raw) {
                    self.settings.selectPresetCorner(c)
                }
            } else if cmd.hasPrefix("set:") {
                let payload = String(cmd.dropFirst(4))
                for pair in payload.split(separator: ";") {
                    let parts = pair.split(separator: "=", maxSplits: 1)
                    guard parts.count == 2 else { continue }
                    let key = String(parts[0])
                    let val = String(parts[1])
                    switch key {
                    case "scripture":
                        if let k = ScriptureKind(rawValue: val) { self.settings.scripture = k }
                    case "background":
                        if let b = BuddhaBackgroundKind(rawValue: val) { self.settings.background = b }
                    case "auraStyle":
                        if let a = AuraColorStyle(rawValue: val) { self.settings.auraStyle = a }
                    case "buddhaOpacity":
                        if let d = Double(val) { self.settings.buddhaOpacity = d }
                    case "textOpacity":
                        if let d = Double(val) { self.settings.textOpacity = d }
                    case "backdropOpacity":
                        if let d = Double(val) { self.settings.backdropOpacity = d }
                    case "fontSize":
                        if let d = Double(val) { self.settings.fontSize = d }
                    case "windowWidth":
                        if let d = Double(val) { self.settings.windowWidth = d }
                    case "windowHeight":
                        if let d = Double(val) { self.settings.windowHeight = d }
                    case "frameScale":
                        if let d = Double(val) { self.settings.setProportionalScale(d) }
                    case "scrollSpeed":
                        if let d = Double(val) { self.settings.scrollSpeed = d }
                    case "fontStyle":
                        if let f = CalligraphyFontStyle(rawValue: val) { self.settings.fontStyle = f }
                    case "corner":
                        if let c = ScreenCorner(rawValue: val) { self.settings.selectPresetCorner(c) }
                    case "isDraggable":
                        self.settings.isDraggable = (val == "true" || val == "1")
                    default:
                        break
                    }
                }
            }
        }
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
