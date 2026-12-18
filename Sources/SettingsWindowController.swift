import AppKit
import UniformTypeIdentifiers

final class SettingsWindowController: NSWindowController, NSTextViewDelegate {
    private let settings = AppSettings.shared
    private var isSyncingUI = false

    private var rootStack: NSStackView!
    private var scripturePopup: NSPopUpButton!
    private var customTextContainer: NSView!
    private var customTextView: NSTextView!
    private var fontPopup: NSPopUpButton!

    private var backgroundPopup: NSPopUpButton!
    private var auraPopup: NSPopUpButton!
    private var customBgPathLabel: NSTextField!

    private var scaleSlider: NSSlider!
    private var scaleValueLabel: NSTextField!

    private var widthSlider: NSSlider!
    private var widthValueLabel: NSTextField!

    private var heightSlider: NSSlider!
    private var heightValueLabel: NSTextField!

    private var buddhaSlider: NSSlider!
    private var buddhaValueLabel: NSTextField!

    private var textSlider: NSSlider!
    private var textValueLabel: NSTextField!

    private var backdropSlider: NSSlider!
    private var backdropValueLabel: NSTextField!

    private var fontSizeSlider: NSSlider!
    private var fontSizeValueLabel: NSTextField!

    private var speedSlider: NSSlider!
    private var speedValueLabel: NSTextField!

    private var cornerSegment: NSSegmentedControl!
    private var dragCheckbox: NSButton!

    init() {
        let panel = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 500, height: 560),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        panel.title = "☸ Cài Đặt Kinh & Hiển Thị"
        panel.appearance = NSAppearance(named: .darkAqua)
        panel.backgroundColor = NSColor(srgbRed: 0.11, green: 0.10, blue: 0.09, alpha: 1.0)
        panel.level = .floating
        panel.isReleasedWhenClosed = false
        panel.center()

        super.init(window: panel)
        buildUI()
        syncFromSettings()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleSettingsDidChange),
            name: AppSettings.didChangeNotification,
            object: nil
        )
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func showAndActivate() {
        syncFromSettings()
        window?.layoutIfNeeded()
        window?.center()
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func buildUI() {
        guard let contentView = window?.contentView else { return }

        rootStack = NSStackView()
        rootStack.orientation = .vertical
        rootStack.alignment = .leading
        rootStack.spacing = 12
        rootStack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(rootStack)

        NSLayoutConstraint.activate([
            rootStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 18),
            rootStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            rootStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            rootStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -18),
            rootStack.widthAnchor.constraint(equalToConstant: 460)
        ])

        let goldColor = NSColor(srgbRed: 0.99, green: 0.82, blue: 0.50, alpha: 1.0)
        let mutedColor = NSColor(srgbRed: 0.72, green: 0.68, blue: 0.62, alpha: 1.0)

        // Header
        let titleLabel = makeLabel("☸ Cài Đặt Kinh Phật & Hình Nền", size: 17, weight: .semibold, color: goldColor)
        let subLabel = makeLabel("Mọi thay đổi và thanh trượt đậm nhạt áp dụng trực tiếp ngay trên góc màn hình.", size: 12, weight: .regular, color: mutedColor)
        let headerStack = NSStackView(views: [titleLabel, subLabel])
        headerStack.orientation = .vertical
        headerStack.alignment = .leading
        headerStack.spacing = 3
        rootStack.addArrangedSubview(headerStack)

        // Section 1: Scripture & Font
        let sec1Stack = makeVerticalStack(spacing: 10)

        scripturePopup = NSPopUpButton(frame: .zero, pullsDown: false)
        scripturePopup.translatesAutoresizingMaskIntoConstraints = false
        for kind in ScriptureKind.allCases {
            scripturePopup.addItem(withTitle: kind.displayName)
            scripturePopup.lastItem?.representedObject = kind.rawValue
        }
        scripturePopup.target = self
        scripturePopup.action = #selector(scriptureChanged)
        sec1Stack.addArrangedSubview(makeLabeledControlRow(label: "Loại kinh / chú:", control: scripturePopup, totalWidth: 432))

        customTextContainer = buildCustomTextEditor(width: 432)
        sec1Stack.addArrangedSubview(customTextContainer)

        fontPopup = NSPopUpButton(frame: .zero, pullsDown: false)
        fontPopup.translatesAutoresizingMaskIntoConstraints = false
        for style in CalligraphyFontStyle.allCases {
            fontPopup.addItem(withTitle: style.displayName)
            fontPopup.lastItem?.representedObject = style.rawValue
        }
        fontPopup.target = self
        fontPopup.action = #selector(fontChanged)
        sec1Stack.addArrangedSubview(makeLabeledControlRow(label: "Kiểu chữ Nho:", control: fontPopup, totalWidth: 432))

        let sec1Card = makeSectionCard(title: "Nội Dung Kinh & Kiểu Chữ Nho", body: sec1Stack)
        rootStack.addArrangedSubview(sec1Card)
        sec1Card.widthAnchor.constraint(equalTo: rootStack.widthAnchor).isActive = true

        // Section 2: Buddha Background
        let sec2Stack = makeVerticalStack(spacing: 8)

        backgroundPopup = NSPopUpButton(frame: .zero, pullsDown: false)
        backgroundPopup.translatesAutoresizingMaskIntoConstraints = false
        for bg in BuddhaBackgroundKind.allCases {
            backgroundPopup.addItem(withTitle: bg.displayName)
            backgroundPopup.lastItem?.representedObject = bg.rawValue
        }
        backgroundPopup.target = self
        backgroundPopup.action = #selector(backgroundChanged)

        let chooseImgButton = NSButton(title: "Chọn ảnh...", target: self, action: #selector(pickCustomBackgroundImage))
        chooseImgButton.bezelStyle = .rounded
        chooseImgButton.translatesAutoresizingMaskIntoConstraints = false
        chooseImgButton.setContentHuggingPriority(.required, for: .horizontal)

        let bgControlRow = NSStackView(views: [backgroundPopup, chooseImgButton])
        bgControlRow.orientation = .horizontal
        bgControlRow.spacing = 8
        bgControlRow.alignment = .centerY
        bgControlRow.translatesAutoresizingMaskIntoConstraints = false
        sec2Stack.addArrangedSubview(makeLabeledControlRow(label: "Hình nền Phật:", control: bgControlRow, totalWidth: 432))

        customBgPathLabel = makeLabel("", size: 11, weight: .regular, color: mutedColor)
        customBgPathLabel.lineBreakMode = .byTruncatingMiddle
        customBgPathLabel.isHidden = true
        sec2Stack.addArrangedSubview(customBgPathLabel)

        auraPopup = NSPopUpButton(frame: .zero, pullsDown: false)
        auraPopup.translatesAutoresizingMaskIntoConstraints = false
        for style in AuraColorStyle.allCases {
            auraPopup.addItem(withTitle: style.displayName)
            auraPopup.lastItem?.representedObject = style.rawValue
        }
        auraPopup.target = self
        auraPopup.action = #selector(auraStyleChanged)
        sec2Stack.addArrangedSubview(makeLabeledControlRow(label: "Màu quầng nền:", control: auraPopup, totalWidth: 432))

        let sec2Card = makeSectionCard(title: "Hình Nền Đức Phật Phía Sau", body: sec2Stack)
        rootStack.addArrangedSubview(sec2Card)
        sec2Card.widthAnchor.constraint(equalTo: rootStack.widthAnchor).isActive = true

        // Section 3A: Size Sliders (Frame Scale, Width, Height, Font Size)
        let secSizeStack = makeVerticalStack(spacing: 8)

        let (rs, ss, ls) = makeSliderRow(label: "Kích thước chung:", minVal: 0.60, maxVal: 1.75, action: #selector(scaleSliderChanged))
        scaleSlider = ss; scaleValueLabel = ls
        secSizeStack.addArrangedSubview(rs)

        let (rw, sw, lw) = makeSliderRow(label: "Chiều rộng khung:", minVal: 220.0, maxVal: 680.0, action: #selector(widthSliderChanged))
        widthSlider = sw; widthValueLabel = lw
        secSizeStack.addArrangedSubview(rw)

        let (rh, sh, lh) = makeSliderRow(label: "Chiều cao khung:", minVal: 240.0, maxVal: 880.0, action: #selector(heightSliderChanged))
        heightSlider = sh; heightValueLabel = lh
        secSizeStack.addArrangedSubview(rh)

        let (rf, sf, lf) = makeSliderRow(label: "Cỡ chữ Kinh:", minVal: 14.0, maxVal: 42.0, action: #selector(fontSizeSliderChanged))
        fontSizeSlider = sf; fontSizeValueLabel = lf
        secSizeStack.addArrangedSubview(rf)

        let secSizeCard = makeSectionCard(title: "Kích Thước Khung & Cỡ Chữ", body: secSizeStack)
        rootStack.addArrangedSubview(secSizeCard)
        secSizeCard.widthAnchor.constraint(equalTo: rootStack.widthAnchor).isActive = true

        // Section 3B: Opacity & Motion Sliders
        let sec3Stack = makeVerticalStack(spacing: 8)

        let (r1, s1, l1) = makeSliderRow(label: "Độ đậm Hình Phật:", minVal: 0.0, maxVal: 1.0, action: #selector(buddhaSliderChanged))
        buddhaSlider = s1; buddhaValueLabel = l1
        sec3Stack.addArrangedSubview(r1)

        let (r2, s2, l2) = makeSliderRow(label: "Độ đậm Chữ Kinh:", minVal: 0.15, maxVal: 1.0, action: #selector(textSliderChanged))
        textSlider = s2; textValueLabel = l2
        sec3Stack.addArrangedSubview(r2)

        let (r3, s3, l3) = makeSliderRow(label: "Độ đậm Quầng Nền:", minVal: 0.0, maxVal: 1.0, action: #selector(backdropSliderChanged))
        backdropSlider = s3; backdropValueLabel = l3
        sec3Stack.addArrangedSubview(r3)

        let (r5, s5, l5) = makeSliderRow(label: "Tốc độ chạy chữ:", minVal: 6.0, maxVal: 60.0, action: #selector(speedSliderChanged))
        speedSlider = s5; speedValueLabel = l5
        sec3Stack.addArrangedSubview(r5)

        let sec3Card = makeSectionCard(title: "Độ Đậm Nhạt & Tốc Độ Chạy", body: sec3Stack)
        rootStack.addArrangedSubview(sec3Card)
        sec3Card.widthAnchor.constraint(equalTo: rootStack.widthAnchor).isActive = true

        // Section 4: Position & Footer Actions
        let posStack = NSStackView()
        posStack.orientation = .horizontal
        posStack.alignment = .centerY
        posStack.spacing = 14
        posStack.translatesAutoresizingMaskIntoConstraints = false

        cornerSegment = NSSegmentedControl(labels: ["Góc trên phải", "Góc dưới phải"], trackingMode: .selectOne, target: self, action: #selector(cornerChanged))
        dragCheckbox = NSButton(checkboxWithTitle: "Cho phép kéo di chuyển", target: self, action: #selector(dragChanged))
        posStack.addArrangedSubview(cornerSegment)
        posStack.addArrangedSubview(dragCheckbox)
        rootStack.addArrangedSubview(posStack)

        let footerRow = NSStackView()
        footerRow.orientation = .horizontal
        footerRow.alignment = .centerY
        footerRow.spacing = 10
        footerRow.translatesAutoresizingMaskIntoConstraints = false

        let resetBtn = NSButton(title: "Khôi phục mặc định", target: self, action: #selector(resetDefaults))
        resetBtn.bezelStyle = .rounded

        let spacer = NSView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)

        let closeBtn = NSButton(title: "Đóng", target: self, action: #selector(closeSettings))
        closeBtn.bezelStyle = .rounded
        closeBtn.keyEquivalent = "\r"

        footerRow.addArrangedSubview(resetBtn)
        footerRow.addArrangedSubview(spacer)
        footerRow.addArrangedSubview(closeBtn)
        rootStack.addArrangedSubview(footerRow)
        footerRow.widthAnchor.constraint(equalTo: rootStack.widthAnchor).isActive = true
    }

    private func buildCustomTextEditor(width: CGFloat) -> NSView {
        let container = NSStackView()
        container.orientation = .vertical
        container.alignment = .leading
        container.spacing = 6
        container.translatesAutoresizingMaskIntoConstraints = false

        let hint = makeLabel("Nhập từng câu kinh/chú trên mỗi dòng (tự động cập nhật):", size: 11, weight: .regular, color: NSColor(srgbRed: 0.80, green: 0.74, blue: 0.64, alpha: 1.0))

        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.borderType = .bezelBorder
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            scrollView.heightAnchor.constraint(equalToConstant: 84),
            scrollView.widthAnchor.constraint(equalToConstant: width)
        ])

        let tv = NSTextView(frame: NSRect(x: 0, y: 0, width: width, height: 84))
        tv.isEditable = true
        tv.isSelectable = true
        tv.isRichText = false
        tv.font = NSFont.systemFont(ofSize: 13)
        tv.textColor = NSColor(srgbRed: 0.99, green: 0.86, blue: 0.62, alpha: 1.0)
        tv.backgroundColor = NSColor(srgbRed: 0.08, green: 0.07, blue: 0.06, alpha: 1.0)
        tv.insertionPointColor = NSColor(srgbRed: 0.99, green: 0.82, blue: 0.50, alpha: 1.0)
        tv.autoresizingMask = [.width]
        tv.delegate = self
        scrollView.documentView = tv
        customTextView = tv

        container.addArrangedSubview(hint)
        container.addArrangedSubview(scrollView)
        return container
    }

    private func makeLabel(_ text: String, size: CGFloat, weight: NSFont.Weight, color: NSColor) -> NSTextField {
        let label = NSTextField(labelWithString: text)
        label.font = NSFont.systemFont(ofSize: size, weight: weight)
        label.textColor = color
        label.lineBreakMode = .byTruncatingTail
        return label
    }

    private func makeSectionCard(title: String, body: NSView) -> NSView {
        let card = NSView()
        card.wantsLayer = true
        card.layer?.backgroundColor = NSColor(srgbRed: 0.15, green: 0.135, blue: 0.115, alpha: 1.0).cgColor
        card.layer?.cornerRadius = 10
        card.layer?.borderWidth = 1
        card.layer?.borderColor = NSColor(srgbRed: 0.99, green: 0.80, blue: 0.45, alpha: 0.18).cgColor
        card.translatesAutoresizingMaskIntoConstraints = false

        let sectionHeader = makeLabel(title.uppercased(), size: 11, weight: .semibold, color: NSColor(srgbRed: 0.95, green: 0.77, blue: 0.46, alpha: 0.92))
        sectionHeader.translatesAutoresizingMaskIntoConstraints = false

        let inner = NSStackView(views: [sectionHeader, body])
        inner.orientation = .vertical
        inner.alignment = .leading
        inner.spacing = 10
        inner.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(inner)

        NSLayoutConstraint.activate([
            inner.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
            inner.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            inner.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            inner.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -12)
        ])

        return card
    }

    private func makeVerticalStack(spacing: CGFloat) -> NSStackView {
        let s = NSStackView()
        s.orientation = .vertical
        s.alignment = .leading
        s.spacing = spacing
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }

    private func makeLabeledControlRow(label: String, control: NSView, totalWidth: CGFloat) -> NSStackView {
        let lbl = makeLabel(label, size: 13, weight: .medium, color: NSColor(srgbRed: 0.93, green: 0.90, blue: 0.85, alpha: 1.0))
        lbl.translatesAutoresizingMaskIntoConstraints = false
        lbl.widthAnchor.constraint(equalToConstant: 118).isActive = true

        let row = NSStackView(views: [lbl, control])
        row.orientation = .horizontal
        row.alignment = .centerY
        row.spacing = 10
        row.translatesAutoresizingMaskIntoConstraints = false
        row.widthAnchor.constraint(equalToConstant: totalWidth).isActive = true
        return row
    }

    private func makeSliderRow(label: String, minVal: Double, maxVal: Double, action: Selector) -> (NSStackView, NSSlider, NSTextField) {
        let lbl = makeLabel(label, size: 13, weight: .medium, color: NSColor(srgbRed: 0.93, green: 0.90, blue: 0.85, alpha: 1.0))
        lbl.translatesAutoresizingMaskIntoConstraints = false
        lbl.widthAnchor.constraint(equalToConstant: 132).isActive = true

        let slider = NSSlider(value: minVal, minValue: minVal, maxValue: maxVal, target: self, action: action)
        slider.isContinuous = true
        slider.translatesAutoresizingMaskIntoConstraints = false
        slider.widthAnchor.constraint(equalToConstant: 224).isActive = true

        let readout = NSTextField(labelWithString: "")
        readout.font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .semibold)
        readout.textColor = NSColor(srgbRed: 0.99, green: 0.82, blue: 0.50, alpha: 1.0)
        readout.alignment = .right
        readout.translatesAutoresizingMaskIntoConstraints = false
        readout.widthAnchor.constraint(equalToConstant: 60).isActive = true

        let row = NSStackView(views: [lbl, slider, readout])
        row.orientation = .horizontal
        row.alignment = .centerY
        row.spacing = 8
        row.translatesAutoresizingMaskIntoConstraints = false
        return (row, slider, readout)
    }

    @objc private func handleSettingsDidChange() {
        syncFromSettings()
    }

    private func syncFromSettings() {
        guard !isSyncingUI else { return }
        isSyncingUI = true
        defer { isSyncingUI = false }

        if let idx = ScriptureKind.allCases.firstIndex(of: settings.scripture) {
            scripturePopup.selectItem(at: idx)
        }
        customTextContainer.isHidden = (settings.scripture != .custom)
        if customTextView.string != settings.customScriptureText {
            customTextView.string = settings.customScriptureText
        }

        if let idx = CalligraphyFontStyle.allCases.firstIndex(of: settings.fontStyle) {
            fontPopup.selectItem(at: idx)
        }

        if let idx = BuddhaBackgroundKind.allCases.firstIndex(of: settings.background) {
            backgroundPopup.selectItem(at: idx)
        }

        if let idx = AuraColorStyle.allCases.firstIndex(of: settings.auraStyle) {
            auraPopup.selectItem(at: idx)
        }

        if settings.background == .customImage && !settings.customBackgroundPath.isEmpty {
            customBgPathLabel.stringValue = "Ảnh đã chọn: \(URL(fileURLWithPath: settings.customBackgroundPath).lastPathComponent)"
            customBgPathLabel.isHidden = false
        } else {
            customBgPathLabel.isHidden = true
        }

        scaleSlider.doubleValue = settings.frameScale
        scaleValueLabel.stringValue = "\(Int(round(settings.frameScale * 100)))%"

        widthSlider.doubleValue = settings.windowWidth
        widthValueLabel.stringValue = "\(Int(round(settings.windowWidth))) px"

        heightSlider.doubleValue = settings.windowHeight
        heightValueLabel.stringValue = "\(Int(round(settings.windowHeight))) px"

        buddhaSlider.doubleValue = settings.buddhaOpacity
        let noBg = (settings.background == .none)
        buddhaSlider.isEnabled = !noBg
        buddhaValueLabel.stringValue = noBg ? "Đang tắt" : "\(Int(round(settings.buddhaOpacity * 100)))%"

        textSlider.doubleValue = settings.textOpacity
        textValueLabel.stringValue = "\(Int(round(settings.textOpacity * 100)))%"

        backdropSlider.doubleValue = settings.backdropOpacity
        backdropValueLabel.stringValue = "\(Int(round(settings.backdropOpacity * 100)))%"

        fontSizeSlider.doubleValue = settings.fontSize
        fontSizeValueLabel.stringValue = "\(Int(round(settings.fontSize))) pt"

        speedSlider.doubleValue = settings.scrollSpeed
        speedValueLabel.stringValue = "\(Int(round(settings.scrollSpeed)))"

        if settings.useCustomPosition {
            cornerSegment.selectedSegment = -1
        } else {
            cornerSegment.selectedSegment = (settings.corner == .topRight) ? 0 : 1
        }
        dragCheckbox.state = settings.isDraggable ? .on : .off
    }

    @objc private func scriptureChanged() {
        guard let raw = scripturePopup.selectedItem?.representedObject as? String,
              let kind = ScriptureKind(rawValue: raw) else { return }
        settings.scripture = kind
    }

    func textDidChange(_ notification: Notification) {
        guard !isSyncingUI else { return }
        settings.customScriptureText = customTextView.string
    }

    @objc private func fontChanged() {
        guard let raw = fontPopup.selectedItem?.representedObject as? String,
              let style = CalligraphyFontStyle(rawValue: raw) else { return }
        settings.fontStyle = style
    }

    @objc private func backgroundChanged() {
        guard let raw = backgroundPopup.selectedItem?.representedObject as? String,
              let bg = BuddhaBackgroundKind(rawValue: raw) else { return }
        if bg == .customImage && settings.customBackgroundPath.isEmpty {
            pickCustomBackgroundImage()
            return
        }
        settings.background = bg
    }

    @objc private func auraStyleChanged() {
        guard let raw = auraPopup.selectedItem?.representedObject as? String,
              let style = AuraColorStyle(rawValue: raw) else { return }
        settings.auraStyle = style
    }

    @objc func pickCustomBackgroundImage() {
        let openPanel = NSOpenPanel()
        openPanel.title = "Chọn ảnh Đức Phật / hình nền phía sau"
        openPanel.canChooseFiles = true
        openPanel.canChooseDirectories = false
        openPanel.allowsMultipleSelection = false
        openPanel.allowedContentTypes = [.png, .jpeg, .heic, .tiff, .webP]
        NSApp.activate(ignoringOtherApps: true)
        if openPanel.runModal() == .OK, let url = openPanel.url {
            settings.customBackgroundPath = url.path
            settings.background = .customImage
        } else {
            syncFromSettings()
        }
    }

    @objc private func scaleSliderChanged() {
        settings.setProportionalScale(scaleSlider.doubleValue)
    }

    @objc private func widthSliderChanged() {
        settings.windowWidth = round(widthSlider.doubleValue)
    }

    @objc private func heightSliderChanged() {
        settings.windowHeight = round(heightSlider.doubleValue)
    }

    @objc private func buddhaSliderChanged() {
        settings.buddhaOpacity = buddhaSlider.doubleValue
    }

    @objc private func textSliderChanged() {
        settings.textOpacity = textSlider.doubleValue
    }

    @objc private func backdropSliderChanged() {
        settings.backdropOpacity = backdropSlider.doubleValue
    }

    @objc private func fontSizeSliderChanged() {
        settings.fontSize = fontSizeSlider.doubleValue
    }

    @objc private func speedSliderChanged() {
        settings.scrollSpeed = speedSlider.doubleValue
    }

    @objc private func cornerChanged() {
        guard cornerSegment.selectedSegment >= 0 else { return }
        settings.selectPresetCorner((cornerSegment.selectedSegment == 0) ? .topRight : .bottomRight)
    }

    @objc private func dragChanged() {
        settings.isDraggable = (dragCheckbox.state == .on)
    }

    @objc private func resetDefaults() {
        settings.resetToDefaults()
    }

    @objc private func closeSettings() {
        window?.orderOut(nil)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}
