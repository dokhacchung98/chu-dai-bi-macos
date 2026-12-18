import AppKit
import CoreGraphics
import CoreText
import QuartzCore

final class SutraScrollView: NSView {
    private struct LayoutItem {
        let attributed: NSAttributedString
        let y: CGFloat
        let height: CGFloat
    }

    private let auraLayer = CALayer()
    private let buddhaLayer = CALayer()
    private let viewportLayer = CALayer()
    private let maskLayer = CAGradientLayer()

    // Chunked virtual tile pool & LRU cache (supports unlimited-length sutras like Kinh Địa Tạng & Chú Lăng Nghiêm)
    private var chunkPool: [CALayer] = []
    private var layoutItems: [LayoutItem] = []
    private var chunkCache: [Int: CGImage] = [:]
    private var chunkLRU: [Int] = []
    private let chunkHeight: CGFloat = 1024.0
    private let maxCachedChunks: Int = 10
    private var numChunks: Int = 1

    private var timer: Timer?
    private var rebuildDebounceTimer: Timer?
    private var lastTick: CFTimeInterval = CACurrentMediaTime()
    private var scrollOffset: CGFloat = 0
    private var cycleHeight: CGFloat = 1000
    private var renderedTileWidth: CGFloat = 0

    private let viewportInsets = NSEdgeInsets(top: 22, left: 16, bottom: 22, right: 16)
    private let horizontalPad: CGFloat = 10.0
    private let settings = AppSettings.shared

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
        layer?.masksToBounds = false

        registerBundledFonts()

        // 1. Soft dark-incense radial aura backdrop (512x512 GPU-stretched)
        auraLayer.contentsGravity = .resize
        layer?.addSublayer(auraLayer)

        // 2. Faint golden Buddha image layer
        buddhaLayer.contentsGravity = .resizeAspect
        layer?.addSublayer(buddhaLayer)

        // 3. Feathered scroll viewport with virtual chunk pool
        viewportLayer.masksToBounds = true
        viewportLayer.backgroundColor = NSColor.clear.cgColor

        maskLayer.colors = [
            NSColor.clear.cgColor,
            NSColor.black.cgColor,
            NSColor.black.cgColor,
            NSColor.clear.cgColor
        ]
        maskLayer.locations = [0.0, 0.14, 0.86, 1.0]
        maskLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        maskLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
        viewportLayer.mask = maskLayer

        for _ in 0..<6 {
            let chunkLayer = CALayer()
            chunkLayer.contentsScale = 2.0
            chunkLayer.isHidden = true
            viewportLayer.addSublayer(chunkLayer)
            chunkPool.append(chunkLayer)
        }
        layer?.addSublayer(viewportLayer)

        layoutSublayers()
        renderAuraBackdrop()
        loadBuddhaArtwork()
        applyLayerOpacities()
        rebuildTextTiles(resetScroll: true)
        startScrolling()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleSettingsChanged(_:)),
            name: AppSettings.didChangeNotification,
            object: nil
        )
    }

    override func layout() {
        super.layout()
        layoutSublayers()
        if abs(viewportLayer.bounds.width - renderedTileWidth) > 0.5 {
            scheduleTextRebuild(resetScroll: false)
        }
    }

    private func layoutSublayers() {
        CATransaction.begin()
        CATransaction.setDisableActions(true)

        auraLayer.frame = bounds
        buddhaLayer.frame = bounds.insetBy(dx: 22, dy: 20)

        let vpRect = CGRect(
            x: viewportInsets.left,
            y: viewportInsets.bottom,
            width: max(40, bounds.width - viewportInsets.left - viewportInsets.right),
            height: max(40, bounds.height - viewportInsets.top - viewportInsets.bottom)
        )
        viewportLayer.frame = vpRect
        maskLayer.frame = viewportLayer.bounds

        updateVisibleChunks()
        CATransaction.commit()
    }

    @objc private func handleSettingsChanged(_ notification: Notification) {
        let aspectRaw = notification.userInfo?["aspect"] as? String ?? SettingsChangeAspect.all.rawValue
        let aspect = SettingsChangeAspect(rawValue: aspectRaw) ?? .all
        let resetScroll = notification.userInfo?["resetScroll"] as? Bool ?? false

        switch aspect {
        case .opacityOnly:
            applyLayerOpacities()
        case .background:
            renderAuraBackdrop()
            loadBuddhaArtwork()
            applyLayerOpacities()
        case .contentOrFont:
            scheduleTextRebuild(resetScroll: resetScroll)
        case .speedOrPause:
            if !settings.isPaused {
                lastTick = CACurrentMediaTime()
            }
        case .layout:
            break
        case .all:
            renderAuraBackdrop()
            loadBuddhaArtwork()
            applyLayerOpacities()
            rebuildTextTiles(resetScroll: resetScroll)
            if !settings.isPaused {
                lastTick = CACurrentMediaTime()
            }
        }
    }

    private func applyLayerOpacities() {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        auraLayer.opacity = Float(settings.backdropOpacity)
        viewportLayer.opacity = Float(settings.textOpacity)
        if settings.background == .none {
            buddhaLayer.isHidden = true
            buddhaLayer.opacity = 0
        } else {
            buddhaLayer.isHidden = false
            buddhaLayer.opacity = Float(settings.buddhaOpacity)
        }
        CATransaction.commit()
    }

    private func registerBundledFonts() {
        guard let resourceURL = Bundle.main.resourceURL else { return }
        let fontsDir = resourceURL.appendingPathComponent("Fonts")
        for style in CalligraphyFontStyle.allCases {
            let fontURL = fontsDir.appendingPathComponent(style.fileName)
            if FileManager.default.fileExists(atPath: fontURL.path) {
                var err: Unmanaged<CFError>?
                CTFontManagerRegisterFontsForURL(fontURL as CFURL, .process, &err)
            }
        }
    }

    private func loadBuddhaArtwork() {
        CATransaction.begin()
        CATransaction.setDisableActions(true)

        switch settings.background {
        case .none:
            buddhaLayer.contents = nil
            buddhaLayer.isHidden = true

        case .customImage:
            let path = settings.customBackgroundPath
            if !path.isEmpty,
               FileManager.default.fileExists(atPath: path),
               let nsImage = NSImage(contentsOfFile: path),
               let feathered = makeFeatheredCustomImage(from: nsImage) {
                buddhaLayer.isHidden = false
                buddhaLayer.contents = feathered
                buddhaLayer.contentsScale = 2.0
            } else {
                buddhaLayer.contents = nil
                buddhaLayer.isHidden = true
            }

        default:
            buddhaLayer.isHidden = false
            if let resourceURL = Bundle.main.resourceURL,
               let fileName = settings.background.bundledFileName {
                let primaryURL = resourceURL.appendingPathComponent(fileName)
                let fallbackURL = resourceURL.appendingPathComponent("buddha.png")
                let targetURL = FileManager.default.fileExists(atPath: primaryURL.path) ? primaryURL : fallbackURL
                if let nsImage = NSImage(contentsOf: targetURL) {
                    var rect = CGRect(origin: .zero, size: nsImage.size)
                    if let cgImg = nsImage.cgImage(forProposedRect: &rect, context: nil, hints: nil) {
                        buddhaLayer.contents = cgImg
                        buddhaLayer.contentsScale = 2.0
                    }
                }
            }
        }

        CATransaction.commit()
    }

    private func makeFeatheredCustomImage(from nsImage: NSImage) -> CGImage? {
        var rect = CGRect(origin: .zero, size: nsImage.size)
        guard let src = nsImage.cgImage(forProposedRect: &rect, context: nil, hints: nil) else { return nil }

        let targetW = 680
        let targetH = 840
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        var pixels = [UInt8](repeating: 0, count: targetW * targetH * 4)

        guard let ctx = CGContext(
            data: &pixels,
            width: targetW,
            height: targetH,
            bitsPerComponent: 8,
            bytesPerRow: targetW * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return src }

        ctx.clear(CGRect(x: 0, y: 0, width: targetW, height: targetH))

        let srcW = CGFloat(src.width)
        let srcH = CGFloat(src.height)
        let scale = min(CGFloat(targetW) / srcW, CGFloat(targetH) / srcH)
        let drawW = srcW * scale
        let drawH = srcH * scale
        let drawX = (CGFloat(targetW) - drawW) * 0.5
        let drawY = (CGFloat(targetH) - drawH) * 0.5

        ctx.interpolationQuality = .high
        ctx.draw(src, in: CGRect(x: drawX, y: drawY, width: drawW, height: drawH))

        func smoothstep(_ e0: Double, _ e1: Double, _ x: Double) -> Double {
            let t = max(0.0, min(1.0, (x - e0) / (e1 - e0)))
            return t * t * (3.0 - 2.0 * t)
        }

        for y in 0..<targetH {
            let ny = (Double(y) / Double(targetH) - 0.50) / 0.48
            for x in 0..<targetW {
                let nx = (Double(x) / Double(targetW) - 0.50) / 0.48
                let dist = sqrt(nx * nx + ny * ny)
                let radial = 1.0 - smoothstep(0.62, 0.96, dist)
                let idx = (y * targetW + x) * 4
                pixels[idx] = UInt8(Double(pixels[idx]) * radial)
                pixels[idx + 1] = UInt8(Double(pixels[idx + 1]) * radial)
                pixels[idx + 2] = UInt8(Double(pixels[idx + 2]) * radial)
                pixels[idx + 3] = UInt8(Double(pixels[idx + 3]) * radial)
            }
        }

        return ctx.makeImage()
    }

    private func renderAuraBackdrop() {
        let w = 512
        let h = 512
        let colorSpace = CGColorSpaceCreateDeviceRGB()

        guard let ctx = CGContext(
            data: nil,
            width: w,
            height: h,
            bitsPerComponent: 8,
            bytesPerRow: w * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return }

        ctx.clear(CGRect(x: 0, y: 0, width: w, height: h))

        ctx.saveGState()
        ctx.translateBy(x: CGFloat(w) * 0.5, y: CGFloat(h) * 0.5)
        ctx.scaleBy(x: CGFloat(w) * 0.5, y: CGFloat(h) * 0.5)

        let stops = settings.auraStyle.gradientStops
        let colors = stops.map {
            CGColor(srgbRed: $0.r, green: $0.g, blue: $0.b, alpha: $0.a)
        } as CFArray

        if let grad = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 0.48, 0.76, 1.0]) {
            ctx.drawRadialGradient(
                grad,
                startCenter: .zero,
                startRadius: 0.0,
                endCenter: .zero,
                endRadius: 0.99,
                options: []
            )
        }
        ctx.restoreGState()

        if let img = ctx.makeImage() {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            auraLayer.contents = img
            auraLayer.contentsScale = 2.0
            CATransaction.commit()
        }
    }

    private func resolveFont(style: CalligraphyFontStyle, size: CGFloat) -> NSFont {
        if let font = NSFont(name: style.rawValue, size: size) {
            return font
        }
        return NSFont(name: "Songti SC", size: size) ?? NSFont.systemFont(ofSize: size, weight: .medium)
    }

    private func scheduleTextRebuild(resetScroll: Bool) {
        rebuildDebounceTimer?.invalidate()
        if resetScroll {
            rebuildTextTiles(resetScroll: true)
            return
        }
        let t = Timer(timeInterval: 0.035, repeats: false) { [weak self] _ in
            self?.rebuildTextTiles(resetScroll: false)
        }
        RunLoop.main.add(t, forMode: .common)
        rebuildDebounceTimer = t
    }

    private func rebuildTextTiles(resetScroll: Bool) {
        let oldCycle = max(1.0, cycleHeight)
        let progress = resetScroll ? 0.0 : (scrollOffset / oldCycle)

        let vpWidth = max(120, viewportLayer.bounds.width)
        let drawWidth = max(80, vpWidth - horizontalPad * 2.0)

        let lines = ScriptureCatalog.lines(for: settings.scripture, customText: settings.customScriptureText)
        let baseSize = max(12.0, round(CGFloat(settings.fontSize) * settings.fontStyle.sizeMultiplier))
        let verseFont = resolveFont(style: settings.fontStyle, size: baseSize)
        let headerFont = resolveFont(style: settings.fontStyle, size: baseSize + 2.0)
        let symbolFont = NSFont.systemFont(ofSize: max(14, baseSize - 5.0), weight: .regular)

        let isLightAura = settings.auraStyle.isLightAura
        let verseColor = isLightAura
            ? NSColor(srgbRed: 1.00, green: 0.88, blue: 0.58, alpha: 0.99)
            : NSColor(srgbRed: 0.99, green: 0.84, blue: 0.56, alpha: 0.98)
        let headerColor = NSColor(srgbRed: 1.00, green: 0.76, blue: 0.36, alpha: 1.00)
        let invocationColor = NSColor(srgbRed: 1.00, green: 0.82, blue: 0.46, alpha: 0.99)

        let shadow = NSShadow()
        if isLightAura {
            shadow.shadowColor = NSColor(srgbRed: 0.16, green: 0.07, blue: 0.0, alpha: 0.98)
            shadow.shadowBlurRadius = 5.5
            shadow.shadowOffset = NSSize(width: 0, height: 1.5)
        } else {
            shadow.shadowColor = NSColor(srgbRed: 0.05, green: 0.02, blue: 0.0, alpha: 0.95)
            shadow.shadowBlurRadius = 4.5
            shadow.shadowOffset = NSSize(width: 0, height: 1.5)
        }

        let pStyle = NSMutableParagraphStyle()
        pStyle.alignment = .center
        pStyle.lineBreakMode = .byWordWrapping
        pStyle.lineSpacing = settings.fontStyle.lineSpacing

        let symbolAttrs: [NSAttributedString.Key: Any] = [
            .font: symbolFont, .foregroundColor: headerColor, .paragraphStyle: pStyle, .shadow: shadow
        ]
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: headerFont, .foregroundColor: headerColor, .paragraphStyle: pStyle, .shadow: shadow
        ]
        let invocationAttrs: [NSAttributedString.Key: Any] = [
            .font: verseFont, .foregroundColor: invocationColor, .paragraphStyle: pStyle, .shadow: shadow
        ]
        let verseAttrs: [NSAttributedString.Key: Any] = [
            .font: verseFont, .foregroundColor: verseColor, .paragraphStyle: pStyle, .shadow: shadow
        ]

        var items: [LayoutItem] = []
        items.reserveCapacity(lines.count)
        var yCursor: CGFloat = 26.0
        let measureBox = NSSize(width: drawWidth, height: .greatestFiniteMagnitude)
        let verseSpacing = settings.fontStyle.verseParagraphSpacing

        for line in lines {
            let attrs: [NSAttributedString.Key: Any]
            let spacingBefore: CGFloat
            let spacingAfter: CGFloat

            switch line.style {
            case .symbol:
                attrs = symbolAttrs; spacingBefore = 6.0; spacingAfter = 12.0
            case .title:
                attrs = titleAttrs; spacingBefore = 2.0; spacingAfter = 8.0
            case .invocation:
                attrs = invocationAttrs; spacingBefore = 0.0; spacingAfter = 8.0
            case .verse:
                attrs = verseAttrs; spacingBefore = 0.0; spacingAfter = verseSpacing
            }

            yCursor += spacingBefore
            let attr = NSAttributedString(string: line.text, attributes: attrs)
            let rect = attr.boundingRect(with: measureBox, options: [.usesLineFragmentOrigin, .usesFontLeading])
            let h = ceil(rect.height)
            items.append(LayoutItem(attributed: attr, y: yCursor, height: h))
            yCursor += h + spacingAfter
        }

        let bottomGap: CGFloat = 56.0
        layoutItems = items
        cycleHeight = max(viewportLayer.bounds.height + 80.0, ceil(yCursor + bottomGap))
        renderedTileWidth = vpWidth
        numChunks = max(1, Int(ceil(cycleHeight / chunkHeight)))
        chunkCache.removeAll(keepingCapacity: true)
        chunkLRU.removeAll(keepingCapacity: true)

        scrollOffset = (progress * cycleHeight).truncatingRemainder(dividingBy: cycleHeight)
        if scrollOffset < 0 { scrollOffset = 0 }

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        updateVisibleChunks()
        CATransaction.commit()
    }

    private func touchLRU(_ chunkIndex: Int) {
        if let existing = chunkLRU.firstIndex(of: chunkIndex) {
            chunkLRU.remove(at: existing)
        }
        chunkLRU.append(chunkIndex)
        while chunkLRU.count > maxCachedChunks {
            let evicted = chunkLRU.removeFirst()
            chunkCache.removeValue(forKey: evicted)
        }
    }

    private func renderChunk(index: Int) -> CGImage? {
        if let cached = chunkCache[index] {
            touchLRU(index)
            return cached
        }

        let chunkStartY = CGFloat(index) * chunkHeight
        let actualChunkH = min(chunkHeight, cycleHeight - chunkStartY)
        guard actualChunkH > 0.5 else { return nil }

        let vpWidth = max(120, renderedTileWidth)
        let drawWidth = max(80, vpWidth - horizontalPad * 2.0)
        let scale: CGFloat = 2.0
        let pixelW = Int(ceil(vpWidth * scale))
        let pixelH = max(2, Int(ceil(actualChunkH * scale)))
        let colorSpace = CGColorSpaceCreateDeviceRGB()

        guard let ctx = CGContext(
            data: nil,
            width: pixelW,
            height: pixelH,
            bitsPerComponent: 8,
            bytesPerRow: pixelW * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }

        ctx.clear(CGRect(x: 0, y: 0, width: pixelW, height: pixelH))
        ctx.setAllowsAntialiasing(true)
        ctx.setShouldAntialias(true)
        ctx.setAllowsFontSmoothing(true)
        ctx.setShouldSmoothFonts(true)

        ctx.translateBy(x: 0, y: CGFloat(pixelH))
        ctx.scaleBy(x: scale, y: -scale)

        // Binary search to locate the first item near chunkStartY (O(log N))
        let seamMargin: CGFloat = 24.0
        let minVisibleY = chunkStartY - seamMargin
        let maxVisibleY = chunkStartY + actualChunkH + seamMargin

        var lo = 0
        var hi = layoutItems.count
        while lo < hi {
            let mid = (lo + hi) >> 1
            if layoutItems[mid].y + layoutItems[mid].height < minVisibleY {
                lo = mid + 1
            } else {
                hi = mid
            }
        }

        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: true)
        var i = lo
        while i < layoutItems.count {
            let item = layoutItems[i]
            if item.y > maxVisibleY { break }
            let drawRect = NSRect(
                x: horizontalPad,
                y: item.y - chunkStartY,
                width: drawWidth,
                height: item.height + 24.0
            )
            item.attributed.draw(with: drawRect, options: [.usesLineFragmentOrigin, .usesFontLeading])
            i += 1
        }
        NSGraphicsContext.restoreGraphicsState()

        guard let cgImg = ctx.makeImage() else { return nil }
        chunkCache[index] = cgImg
        touchLRU(index)
        return cgImg
    }

    private func updateVisibleChunks() {
        guard numChunks > 0, cycleHeight > 1, !chunkPool.isEmpty else { return }

        let vpWidth = viewportLayer.bounds.width
        let vpHeight = viewportLayer.bounds.height
        let tileW = renderedTileWidth > 0 ? renderedTileWidth : vpWidth
        let tileX = (vpWidth - tileW) * 0.5

        let normalizedOffset = scrollOffset.truncatingRemainder(dividingBy: cycleHeight)
        var chunkIdx = min(numChunks - 1, max(0, Int(floor(normalizedOffset / chunkHeight))))
        var yTop = CGFloat(chunkIdx) * chunkHeight - normalizedOffset

        var poolIdx = 0
        while yTop < vpHeight && poolIdx < chunkPool.count {
            let cStart = CGFloat(chunkIdx) * chunkHeight
            let cHeight = min(chunkHeight, cycleHeight - cStart)
            if cHeight <= 0.5 {
                chunkIdx = (chunkIdx + 1) % numChunks
                continue
            }

            let layer = chunkPool[poolIdx]
            layer.isHidden = false
            layer.contents = renderChunk(index: chunkIdx)
            layer.contentsScale = 2.0
            layer.frame = CGRect(x: tileX, y: vpHeight - yTop - cHeight, width: tileW, height: cHeight)

            yTop += cHeight
            chunkIdx = (chunkIdx + 1) % numChunks
            poolIdx += 1
        }

        while poolIdx < chunkPool.count {
            let layer = chunkPool[poolIdx]
            layer.isHidden = true
            layer.contents = nil
            poolIdx += 1
        }
    }

    private func startScrolling() {
        timer?.invalidate()
        lastTick = CACurrentMediaTime()
        let t = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func tick() {
        let now = CACurrentMediaTime()
        let dt = min(0.1, max(0.0, now - lastTick))
        lastTick = now

        guard !settings.isPaused, cycleHeight > 1 else { return }

        scrollOffset += CGFloat(settings.scrollSpeed) * CGFloat(dt)
        if scrollOffset >= cycleHeight {
            scrollOffset = scrollOffset.truncatingRemainder(dividingBy: cycleHeight)
        }

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        updateVisibleChunks()
        CATransaction.commit()
    }

    deinit {
        timer?.invalidate()
        rebuildDebounceTimer?.invalidate()
        NotificationCenter.default.removeObserver(self)
    }
}
