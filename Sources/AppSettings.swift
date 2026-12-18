import AppKit
import Foundation

enum ScreenCorner: String, CaseIterable {
    case topRight
    case bottomRight
}

enum CalligraphyFontStyle: String, CaseIterable {
    case charmBold = "Charm-Bold"
    case spectralSemiBold = "Spectral-SemiBold"
    case hyHuaGuan = "LFHYHuaGuan-MediumW"
    case sriracha = "Sriracha-Regular"
    case merienda = "Merienda-Regular"
    case thuphapXuan = "ThuphapXuan"
    case thuphapThanhCong = "ThuPhapthanhcong"
    case nghichThuyHan = "LFNghichThuyHan-Regular"

    var displayName: String {
        switch self {
        case .charmBold: return "Kinh Thư Cổ Điển (Rất dễ đọc)"
        case .spectralSemiBold: return "Chữ In Kinh Sách (Rõ nét nhất)"
        case .hyHuaGuan: return "Hán Phong Khải Thư (Chữ Nho dễ đọc)"
        case .sriracha: return "Bút Lông Thanh Thoát (Dễ nhìn)"
        case .merienda: return "Thư Pháp Khắc Gỗ (Đậm & Rõ)"
        case .thuphapXuan: return "Thư Pháp Ông Đồ (Nét bay bổng)"
        case .thuphapThanhCong: return "Thư Pháp Thành Công (Ông Đồ đậm)"
        case .nghichThuyHan: return "Nghịch Thủy Hàn (Nét tròn)"
        }
    }

    var fileName: String {
        switch self {
        case .charmBold: return "Charm-Bold.ttf"
        case .spectralSemiBold: return "Spectral-SemiBold.ttf"
        case .hyHuaGuan: return "LFHYHuaGuan.ttf"
        case .sriracha: return "Sriracha-Regular.ttf"
        case .merienda: return "Merienda.ttf"
        case .thuphapXuan: return "ThuphapXuan.ttf"
        case .thuphapThanhCong: return "ThuPhapThanhCong.ttf"
        case .nghichThuyHan: return "LFNghichThuyHan.ttf"
        }
    }

    var lineSpacing: CGFloat {
        switch self {
        case .charmBold: return 4.0
        case .spectralSemiBold: return 4.5
        case .hyHuaGuan: return 4.0
        case .sriracha: return 4.0
        case .merienda: return 4.5
        case .thuphapXuan: return 2.0
        case .thuphapThanhCong: return 3.0
        case .nghichThuyHan: return 5.0
        }
    }

    var verseParagraphSpacing: CGFloat {
        switch self {
        case .charmBold: return 11.0
        case .spectralSemiBold: return 11.5
        case .hyHuaGuan: return 11.0
        case .sriracha: return 11.0
        case .merienda: return 11.5
        case .thuphapXuan: return 8.0
        case .thuphapThanhCong: return 9.0
        case .nghichThuyHan: return 12.0
        }
    }

    var sizeMultiplier: CGFloat {
        switch self {
        case .charmBold: return 1.0
        case .spectralSemiBold: return 0.92
        case .hyHuaGuan: return 0.96
        case .sriracha: return 0.92
        case .merienda: return 0.90
        case .thuphapXuan: return 1.0
        case .thuphapThanhCong: return 1.0
        case .nghichThuyHan: return 0.95
        }
    }
}

enum BuddhaBackgroundKind: String, CaseIterable {
    case shakyamuni = "shakyamuni"
    case aDiDa = "aDiDa"
    case duocSu = "duocSu"
    case diLac = "diLac"
    case quanAm = "quanAm"
    case daiTheChi = "daiTheChi"
    case diaTang = "diaTang"
    case vanThu = "vanThu"
    case phoHien = "phoHien"
    case lotusHalo = "lotusHalo"
    case none = "none"
    case customImage = "customImage"

    var displayName: String {
        switch self {
        case .shakyamuni: return "Phật Thích Ca Tọa Thiền"
        case .aDiDa: return "Phật A Di Đà Tiếp Dẫn"
        case .duocSu: return "Phật Dược Sư Lưu Ly Quang"
        case .diLac: return "Phật Di Lặc Hoan Hỷ"
        case .quanAm: return "Quán Thế Âm Bồ Tát"
        case .daiTheChi: return "Đại Thế Chí Bồ Tát"
        case .diaTang: return "Địa Tạng Vương Bồ Tát"
        case .vanThu: return "Văn Thù Sư Lợi Bồ Tát"
        case .phoHien: return "Phổ Hiền Bồ Tát"
        case .lotusHalo: return "Hoa Sen & Hào Quang"
        case .none: return "Không có hình nền (Chỉ chữ)"
        case .customImage: return "Ảnh tùy chọn từ máy"
        }
    }

    var bundledFileName: String? {
        switch self {
        case .shakyamuni: return "buddha_shakyamuni.png"
        case .aDiDa: return "buddha_adida.png"
        case .duocSu: return "buddha_duocsu.png"
        case .diLac: return "buddha_dilac.png"
        case .quanAm: return "buddha_quanam.png"
        case .daiTheChi: return "buddha_daithechi.png"
        case .diaTang: return "buddha_diatang.png"
        case .vanThu: return "buddha_vanthu.png"
        case .phoHien: return "buddha_phohien.png"
        case .lotusHalo: return "buddha_lotus.png"
        case .none, .customImage: return nil
        }
    }
}

enum AuraColorStyle: String, CaseIterable {
    case paleGold = "paleGold"
    case lotusCream = "lotusCream"
    case warmAmber = "warmAmber"
    case bronzeIncense = "bronzeIncense"
    case darkCharcoal = "darkCharcoal"

    var displayName: String {
        switch self {
        case .paleGold: return "Vàng nhạt (Hào quang Phật)"
        case .lotusCream: return "Vàng kem dịu (Ánh trăng)"
        case .warmAmber: return "Vàng cam ấm (Ánh nến)"
        case .bronzeIncense: return "Nâu đồng trầm (Khói hương)"
        case .darkCharcoal: return "Đen trầm (Tương phản cao)"
        }
    }

    var isLightAura: Bool {
        switch self {
        case .paleGold, .lotusCream, .warmAmber: return true
        case .bronzeIncense, .darkCharcoal: return false
        }
    }

    var gradientStops: [(r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat)] {
        switch self {
        case .paleGold:
            return [
                (1.00, 0.90, 0.56, 0.65),
                (0.99, 0.84, 0.46, 0.46),
                (0.96, 0.76, 0.36, 0.20),
                (0.95, 0.74, 0.34, 0.00)
            ]
        case .lotusCream:
            return [
                (1.00, 0.95, 0.76, 0.60),
                (0.99, 0.91, 0.66, 0.42),
                (0.97, 0.85, 0.54, 0.18),
                (0.96, 0.84, 0.52, 0.00)
            ]
        case .warmAmber:
            return [
                (0.98, 0.72, 0.30, 0.65),
                (0.95, 0.62, 0.22, 0.45),
                (0.90, 0.52, 0.15, 0.20),
                (0.88, 0.50, 0.14, 0.00)
            ]
        case .bronzeIncense:
            return [
                (0.28, 0.18, 0.07, 0.85),
                (0.24, 0.15, 0.05, 0.68),
                (0.18, 0.11, 0.04, 0.32),
                (0.14, 0.08, 0.02, 0.00)
            ]
        case .darkCharcoal:
            return [
                (0.06, 0.04, 0.015, 1.00),
                (0.055, 0.035, 0.012, 0.84),
                (0.05, 0.03, 0.01, 0.38),
                (0.04, 0.025, 0.008, 0.00)
            ]
        }
    }
}

enum SettingsChangeAspect: String {
    case all
    case opacityOnly
    case contentOrFont
    case background
    case layout
    case speedOrPause
}

final class AppSettings {
    static let shared = AppSettings()
    static let didChangeNotification = Notification.Name("AppSettingsDidChange")

    private let defaults = UserDefaults.standard

    static let defaultWindowWidth: Double = 340.0
    static let defaultWindowHeight: Double = 430.0

    private enum Keys {
        static let scripture = "chudaibi.scripture"
        static let customScriptureText = "chudaibi.customScriptureText"
        static let background = "chudaibi.background"
        static let customBackgroundPath = "chudaibi.customBackgroundPath"
        static let auraStyle = "chudaibi.auraStyle"
        static let buddhaOpacity = "chudaibi.buddhaOpacity"
        static let textOpacity = "chudaibi.textOpacity"
        static let backdropOpacity = "chudaibi.backdropOpacity"
        static let fontSize = "chudaibi.fontSize"
        static let windowWidth = "chudaibi.windowWidth"
        static let windowHeight = "chudaibi.windowHeight"
        static let scrollSpeed = "chudaibi.scrollSpeed"
        static let fontStyle = "chudaibi.fontStyle"
        static let corner = "chudaibi.corner"
        static let useCustomPosition = "chudaibi.useCustomPosition"
        static let customOriginX = "chudaibi.customOriginX"
        static let customOriginY = "chudaibi.customOriginY"
    }

    static let defaultCustomScripture = """
    Nam Mô A Di Đà Phật
    Nam Mô Đại Bi Quán Thế Âm Bồ Tát
    Nguyện đem công đức này
    Hướng về khắp tất cả
    Đệ tử và chúng sanh
    Đều trọn thành Phật đạo
    """

    var scripture: ScriptureKind {
        didSet {
            defaults.set(scripture.rawValue, forKey: Keys.scripture)
            notify(.contentOrFont, resetScroll: true)
        }
    }

    var customScriptureText: String {
        didSet {
            defaults.set(customScriptureText, forKey: Keys.customScriptureText)
            if scripture == .custom {
                notify(.contentOrFont, resetScroll: true)
            }
        }
    }

    var background: BuddhaBackgroundKind {
        didSet {
            defaults.set(background.rawValue, forKey: Keys.background)
            notify(.background)
        }
    }

    var customBackgroundPath: String {
        didSet {
            defaults.set(customBackgroundPath, forKey: Keys.customBackgroundPath)
            if background == .customImage {
                notify(.background)
            }
        }
    }

    var auraStyle: AuraColorStyle {
        didSet {
            defaults.set(auraStyle.rawValue, forKey: Keys.auraStyle)
            let contrastChanged = (oldValue.isLightAura != auraStyle.isLightAura)
            notify(contrastChanged ? .all : .background, resetScroll: false)
        }
    }

    var buddhaOpacity: Double {
        didSet {
            let clamped = min(1.0, max(0.0, buddhaOpacity))
            if clamped != buddhaOpacity { buddhaOpacity = clamped; return }
            defaults.set(buddhaOpacity, forKey: Keys.buddhaOpacity)
            notify(.opacityOnly)
        }
    }

    var textOpacity: Double {
        didSet {
            let clamped = min(1.0, max(0.15, textOpacity))
            if clamped != textOpacity { textOpacity = clamped; return }
            defaults.set(textOpacity, forKey: Keys.textOpacity)
            notify(.opacityOnly)
        }
    }

    var backdropOpacity: Double {
        didSet {
            let clamped = min(1.0, max(0.0, backdropOpacity))
            if clamped != backdropOpacity { backdropOpacity = clamped; return }
            defaults.set(backdropOpacity, forKey: Keys.backdropOpacity)
            notify(.opacityOnly)
        }
    }

    var fontSize: Double {
        didSet {
            let clamped = min(42.0, max(14.0, fontSize))
            if clamped != fontSize { fontSize = clamped; return }
            defaults.set(fontSize, forKey: Keys.fontSize)
            notify(.contentOrFont, resetScroll: false)
        }
    }

    var windowWidth: Double {
        didSet {
            let clamped = min(680.0, max(220.0, windowWidth))
            if clamped != windowWidth { windowWidth = clamped; return }
            defaults.set(windowWidth, forKey: Keys.windowWidth)
            notify(.layout)
        }
    }

    var windowHeight: Double {
        didSet {
            let clamped = min(880.0, max(240.0, windowHeight))
            if clamped != windowHeight { windowHeight = clamped; return }
            defaults.set(windowHeight, forKey: Keys.windowHeight)
            notify(.layout)
        }
    }

    var frameScale: Double {
        let avg = ((windowWidth / Self.defaultWindowWidth) + (windowHeight / Self.defaultWindowHeight)) * 0.5
        return min(1.75, max(0.60, avg))
    }

    func setProportionalScale(_ scale: Double) {
        let clampedScale = min(1.75, max(0.60, scale))
        suppressNotifications = true
        windowWidth = round(Self.defaultWindowWidth * clampedScale)
        windowHeight = round(Self.defaultWindowHeight * clampedScale)
        suppressNotifications = false
        notify(.layout)
    }

    var scrollSpeed: Double {
        didSet {
            let clamped = min(60.0, max(6.0, scrollSpeed))
            if clamped != scrollSpeed { scrollSpeed = clamped; return }
            defaults.set(scrollSpeed, forKey: Keys.scrollSpeed)
            notify(.speedOrPause)
        }
    }

    var fontStyle: CalligraphyFontStyle {
        didSet {
            defaults.set(fontStyle.rawValue, forKey: Keys.fontStyle)
            notify(.contentOrFont, resetScroll: false)
        }
    }

    var corner: ScreenCorner {
        didSet {
            defaults.set(corner.rawValue, forKey: Keys.corner)
            notify(.layout)
        }
    }

    var useCustomPosition: Bool {
        didSet {
            defaults.set(useCustomPosition, forKey: Keys.useCustomPosition)
        }
    }

    var customOriginX: Double {
        didSet {
            defaults.set(customOriginX, forKey: Keys.customOriginX)
        }
    }

    var customOriginY: Double {
        didSet {
            defaults.set(customOriginY, forKey: Keys.customOriginY)
        }
    }

    func saveCustomOrigin(x: Double, y: Double, notifyIfFirst: Bool = true) {
        let wasCustom = useCustomPosition
        customOriginX = x
        customOriginY = y
        useCustomPosition = true
        if notifyIfFirst && !wasCustom {
            notify(.layout)
        }
    }

    func selectPresetCorner(_ newCorner: ScreenCorner) {
        suppressNotifications = true
        useCustomPosition = false
        corner = newCorner
        suppressNotifications = false
        notify(.layout)
    }

    var isDraggable: Bool = false {
        didSet {
            notify(.layout)
        }
    }

    var isPaused: Bool = false {
        didSet {
            notify(.speedOrPause)
        }
    }

    private var suppressNotifications = false

    private init() {
        self.scripture = ScriptureKind(rawValue: defaults.string(forKey: Keys.scripture) ?? "") ?? .chuDaiBi
        self.customScriptureText = defaults.string(forKey: Keys.customScriptureText) ?? Self.defaultCustomScripture
        self.background = BuddhaBackgroundKind(rawValue: defaults.string(forKey: Keys.background) ?? "") ?? .shakyamuni
        self.customBackgroundPath = defaults.string(forKey: Keys.customBackgroundPath) ?? ""
        self.auraStyle = AuraColorStyle(rawValue: defaults.string(forKey: Keys.auraStyle) ?? "") ?? .paleGold
        self.buddhaOpacity = defaults.object(forKey: Keys.buddhaOpacity) as? Double ?? 0.34
        self.textOpacity = defaults.object(forKey: Keys.textOpacity) as? Double ?? 0.98
        self.backdropOpacity = defaults.object(forKey: Keys.backdropOpacity) as? Double ?? 0.45
        self.fontSize = defaults.object(forKey: Keys.fontSize) as? Double ?? 23.0
        self.windowWidth = defaults.object(forKey: Keys.windowWidth) as? Double ?? Self.defaultWindowWidth
        self.windowHeight = defaults.object(forKey: Keys.windowHeight) as? Double ?? Self.defaultWindowHeight
        self.scrollSpeed = defaults.object(forKey: Keys.scrollSpeed) as? Double ?? 22.0
        self.fontStyle = CalligraphyFontStyle(rawValue: defaults.string(forKey: Keys.fontStyle) ?? "") ?? .thuphapXuan
        self.corner = ScreenCorner(rawValue: defaults.string(forKey: Keys.corner) ?? "") ?? .topRight
        self.useCustomPosition = defaults.bool(forKey: Keys.useCustomPosition)
        self.customOriginX = defaults.object(forKey: Keys.customOriginX) as? Double ?? 0.0
        self.customOriginY = defaults.object(forKey: Keys.customOriginY) as? Double ?? 0.0
    }

    func resetToDefaults() {
        suppressNotifications = true
        scripture = .chuDaiBi
        background = .shakyamuni
        auraStyle = .paleGold
        buddhaOpacity = 0.34
        textOpacity = 0.98
        backdropOpacity = 0.45
        fontSize = 23.0
        windowWidth = Self.defaultWindowWidth
        windowHeight = Self.defaultWindowHeight
        scrollSpeed = 22.0
        fontStyle = .thuphapXuan
        corner = .topRight
        useCustomPosition = false
        isDraggable = false
        isPaused = false
        suppressNotifications = false
        notify(.all, resetScroll: true)
    }

    private func notify(_ aspect: SettingsChangeAspect, resetScroll: Bool = false) {
        guard !suppressNotifications else { return }
        NotificationCenter.default.post(
            name: Self.didChangeNotification,
            object: self,
            userInfo: ["aspect": aspect.rawValue, "resetScroll": resetScroll]
        )
    }
}
