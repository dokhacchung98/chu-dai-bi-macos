import Foundation

struct SutraLine {
    let text: String
    let style: Style

    enum Style {
        case symbol
        case title
        case invocation
        case verse
    }
}

enum ScriptureKind: String, CaseIterable {
    case chuDaiBi = "chuDaiBi"
    case chuLangNghiem = "chuLangNghiem"
    case kinhDiaTang = "kinhDiaTang"
    case batNhaTamKinh = "batNhaTamKinh"
    case chuVangSanh = "chuVangSanh"
    case chuDuocSu = "chuDuocSu"
    case niemPhatTuHoang = "niemPhatTuHoang"
    case custom = "custom"

    var displayName: String {
        switch self {
        case .chuDaiBi: return "Chú Đại Bi (84 câu)"
        case .chuLangNghiem: return "Chú Lăng Nghiêm (Đủ 5 Đệ)"
        case .kinhDiaTang: return "Kinh Địa Tạng Bồ Tát Bổn Nguyện (13 Phẩm)"
        case .batNhaTamKinh: return "Bát Nhã Ba La Mật Đa Tâm Kinh"
        case .chuVangSanh: return "Chú Vãng Sanh (Tịnh Độ)"
        case .chuDuocSu: return "Chú Dược Sư (Quán Đảnh Chân Ngôn)"
        case .niemPhatTuHoang: return "Niệm Phật & Tứ Hoằng Thệ Nguyện"
        case .custom: return "Kinh / Chú Tùy Chỉnh (Tự nhập)"
        }
    }
}

enum ScriptureCatalog {
    private static var bundledCache: [String: [SutraLine]] = [:]

    private static func loadBundledSutra(fileName: String, fallbackTitle: String) -> [SutraLine] {
        if let cached = bundledCache[fileName] {
            return cached
        }
        guard let resURL = Bundle.main.resourceURL else {
            return [SutraLine(text: fallbackTitle, style: .title)]
        }
        let fileURL = resURL.appendingPathComponent("Texts/\(fileName)")
        guard let content = try? String(contentsOf: fileURL, encoding: .utf8) else {
            return [SutraLine(text: fallbackTitle, style: .title)]
        }

        var parsed: [SutraLine] = []
        parsed.reserveCapacity(1024)
        for rawLine in content.split(separator: "\n", omittingEmptySubsequences: true) {
            guard let sep = rawLine.firstIndex(of: "|") else { continue }
            let tag = rawLine[..<sep]
            let body = String(rawLine[rawLine.index(after: sep)...])
            let style: SutraLine.Style
            switch tag {
            case "SYMBOL": style = .symbol
            case "TITLE": style = .title
            case "INVOCATION": style = .invocation
            default: style = .verse
            }
            parsed.append(SutraLine(text: body, style: style))
        }
        if !parsed.isEmpty {
            bundledCache[fileName] = parsed
            return parsed
        }
        return [SutraLine(text: fallbackTitle, style: .title)]
    }

    static func lines(for kind: ScriptureKind, customText: String) -> [SutraLine] {
        switch kind {
        case .chuDaiBi:
            return chuDaiBiLines
        case .chuLangNghiem:
            return loadBundledSutra(fileName: "chu_lang_nghiem.txt", fallbackTitle: "Thủ Lăng Nghiêm Thần Chú")
        case .kinhDiaTang:
            return loadBundledSutra(fileName: "kinh_dia_tang.txt", fallbackTitle: "Kinh Địa Tạng Bồ Tát Bổn Nguyện")
        case .batNhaTamKinh:
            return batNhaTamKinhLines
        case .chuVangSanh:
            return chuVangSanhLines
        case .chuDuocSu:
            return chuDuocSuLines
        case .niemPhatTuHoang:
            return niemPhatTuHoangLines
        case .custom:
            let rawLines = customText
                .components(separatedBy: .newlines)
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
            if rawLines.isEmpty {
                return [
                    SutraLine(text: "☸", style: .symbol),
                    SutraLine(text: "Nam Mô A Di Đà Phật", style: .invocation),
                    SutraLine(text: "Nam Mô A Di Đà Phật", style: .invocation),
                    SutraLine(text: "Nam Mô A Di Đà Phật", style: .invocation)
                ]
            }
            var result: [SutraLine] = [SutraLine(text: "☸", style: .symbol)]
            for (idx, line) in rawLines.enumerated() {
                result.append(SutraLine(text: line, style: idx == 0 ? .title : .verse))
            }
            return result
        }
    }

    static let chuDaiBiLines: [SutraLine] = [
        SutraLine(text: "☸", style: .symbol),
        SutraLine(text: "Thiên Thủ Thiên Nhãn", style: .title),
        SutraLine(text: "Vô Ngại Đại Bi Tâm Đà La Ni", style: .title),
        SutraLine(text: "Nam Mô Đại Bi Hội Thượng Phật Bồ Tát", style: .invocation),
        SutraLine(text: "Nam Mô Đại Bi Hội Thượng Phật Bồ Tát", style: .invocation),
        SutraLine(text: "Nam Mô Đại Bi Hội Thượng Phật Bồ Tát", style: .invocation),
        SutraLine(text: "☸", style: .symbol),

        // 84 câu Chú Đại Bi (phiên âm Hán - Việt chuẩn)
        SutraLine(text: "Nam mô hắc ra đát na đa ra dạ da", style: .verse),
        SutraLine(text: "Nam mô a rị da", style: .verse),
        SutraLine(text: "Bà lô yết đế thước bát ra da", style: .verse),
        SutraLine(text: "Bồ đề tát đỏa bà da", style: .verse),
        SutraLine(text: "Ma ha tát đỏa bà da", style: .verse),
        SutraLine(text: "Ma ha ca lô ni ca da", style: .verse),
        SutraLine(text: "Án", style: .verse),
        SutraLine(text: "Tát bàn ra phạt duệ", style: .verse),
        SutraLine(text: "Số đát na đát tỏa", style: .verse),
        SutraLine(text: "Nam mô tất kiết lật đỏa y mông a rị da", style: .verse),
        SutraLine(text: "Bà lô yết đế thất Phật ra lăng đà bà", style: .verse),
        SutraLine(text: "Nam mô na ra cẩn trì", style: .verse),
        SutraLine(text: "Hê rị ma ha bàn đa sa mế", style: .verse),
        SutraLine(text: "Tát bà a tha đậu du bằng", style: .verse),
        SutraLine(text: "A thệ dựng", style: .verse),
        SutraLine(text: "Tát bà tát đa na ma bà già", style: .verse),
        SutraLine(text: "Ma phạt đạt đậu", style: .verse),
        SutraLine(text: "Đát điệt tha", style: .verse),
        SutraLine(text: "Án a bà lô hê", style: .verse),
        SutraLine(text: "Lô ca đế", style: .verse),
        SutraLine(text: "Ca ra đế", style: .verse),
        SutraLine(text: "Di hê rị", style: .verse),
        SutraLine(text: "Ma ha bồ đề tát đỏa", style: .verse),
        SutraLine(text: "Tát bà tát bà", style: .verse),
        SutraLine(text: "Ma ra ma ra", style: .verse),
        SutraLine(text: "Ma hê ma hê rị đà dựng", style: .verse),
        SutraLine(text: "Câu lô câu lô yết mông", style: .verse),
        SutraLine(text: "Độ lô độ lô phạt xà da đế", style: .verse),
        SutraLine(text: "Ma ha phạt xà da đế", style: .verse),
        SutraLine(text: "Đà ra đà ra", style: .verse),
        SutraLine(text: "Địa rị ni", style: .verse),
        SutraLine(text: "Thất Phật ra da", style: .verse),
        SutraLine(text: "Giá ra giá ra", style: .verse),
        SutraLine(text: "Mạ mạ phạt ma ra", style: .verse),
        SutraLine(text: "Mục đế lệ", style: .verse),
        SutraLine(text: "Y hê y hê", style: .verse),
        SutraLine(text: "Thất na thất na", style: .verse),
        SutraLine(text: "A ra sâm Phật ra xá lợi", style: .verse),
        SutraLine(text: "Phạt sa phạt sâm", style: .verse),
        SutraLine(text: "Phật ra xá da", style: .verse),
        SutraLine(text: "Hô lô hô lô ma ra", style: .verse),
        SutraLine(text: "Hô lô hô lô hê rị", style: .verse),
        SutraLine(text: "Ta ra ta ra", style: .verse),
        SutraLine(text: "Tất rị tất rị", style: .verse),
        SutraLine(text: "Tô rô tô rô", style: .verse),
        SutraLine(text: "Bồ đề dạ bồ đề dạ", style: .verse),
        SutraLine(text: "Bồ đà dạ bồ đà dạ", style: .verse),
        SutraLine(text: "Di đế rị dạ", style: .verse),
        SutraLine(text: "Na ra cẩn trì", style: .verse),
        SutraLine(text: "Địa rị sắc ni na", style: .verse),
        SutraLine(text: "Ba dạ ma na", style: .verse),
        SutraLine(text: "Ta bà ha", style: .verse),
        SutraLine(text: "Tất đà dạ", style: .verse),
        SutraLine(text: "Ta bà ha", style: .verse),
        SutraLine(text: "Ma ha tất đà dạ", style: .verse),
        SutraLine(text: "Ta bà ha", style: .verse),
        SutraLine(text: "Tất đà du nghệ", style: .verse),
        SutraLine(text: "Thất bàn ra dạ", style: .verse),
        SutraLine(text: "Ta bà ha", style: .verse),
        SutraLine(text: "Na ra cẩn trì", style: .verse),
        SutraLine(text: "Ta bà ha", style: .verse),
        SutraLine(text: "Ma ra na ra", style: .verse),
        SutraLine(text: "Ta bà ha", style: .verse),
        SutraLine(text: "Tất ra tăng a mục khê da", style: .verse),
        SutraLine(text: "Ta bà ha", style: .verse),
        SutraLine(text: "Ta bà ma ha a tất đà dạ", style: .verse),
        SutraLine(text: "Ta bà ha", style: .verse),
        SutraLine(text: "Giả kiết ra a tất đà dạ", style: .verse),
        SutraLine(text: "Ta bà ha", style: .verse),
        SutraLine(text: "Ba đà ma yết tất đà dạ", style: .verse),
        SutraLine(text: "Ta bà ha", style: .verse),
        SutraLine(text: "Na ra cẩn trì bàn đà ra dạ", style: .verse),
        SutraLine(text: "Ta bà ha", style: .verse),
        SutraLine(text: "Ma bà lợi thắng yết ra dạ", style: .verse),
        SutraLine(text: "Ta bà ha", style: .verse),
        SutraLine(text: "Nam mô hắc ra đát na đa ra dạ da", style: .verse),
        SutraLine(text: "Nam mô a rị da", style: .verse),
        SutraLine(text: "Bà lô yết đế", style: .verse),
        SutraLine(text: "Thước bàn ra dạ", style: .verse),
        SutraLine(text: "Ta bà ha", style: .verse),
        SutraLine(text: "Án tất điện đô", style: .verse),
        SutraLine(text: "Mạn đà ra", style: .verse),
        SutraLine(text: "Bạt đà dạ", style: .verse),
        SutraLine(text: "Ta bà ha", style: .verse),

        // Lặp lại 4 câu cuối thêm 2 lần
        SutraLine(text: "Án tất điện đô", style: .verse),
        SutraLine(text: "Mạn đà ra", style: .verse),
        SutraLine(text: "Bạt đà dạ", style: .verse),
        SutraLine(text: "Ta bà ha", style: .verse),
        SutraLine(text: "Án tất điện đô", style: .verse),
        SutraLine(text: "Mạn đà ra", style: .verse),
        SutraLine(text: "Bạt đà dạ", style: .verse),
        SutraLine(text: "Ta bà ha", style: .verse)
    ]

    static let batNhaTamKinhLines: [SutraLine] = [
        SutraLine(text: "☸", style: .symbol),
        SutraLine(text: "Ma Ha Bát Nhã Ba La Mật Đa", style: .title),
        SutraLine(text: "Tâm Kinh", style: .title),
        SutraLine(text: "Nam Mô Bát Nhã Hội Thượng Phật Bồ Tát", style: .invocation),
        SutraLine(text: "Nam Mô Bát Nhã Hội Thượng Phật Bồ Tát", style: .invocation),
        SutraLine(text: "Nam Mô Bát Nhã Hội Thượng Phật Bồ Tát", style: .invocation),
        SutraLine(text: "☸", style: .symbol),

        SutraLine(text: "Quán Tự Tại Bồ Tát", style: .verse),
        SutraLine(text: "Hành thâm Bát nhã Ba la mật đa thời", style: .verse),
        SutraLine(text: "Chiếu kiến ngũ uẩn giai không", style: .verse),
        SutraLine(text: "Độ nhứt thiết khổ ách", style: .verse),
        SutraLine(text: "Xá Lợi Tử", style: .verse),
        SutraLine(text: "Sắc bất dị không, không bất dị sắc", style: .verse),
        SutraLine(text: "Sắc tức thị không, không tức thị sắc", style: .verse),
        SutraLine(text: "Thọ, tưởng, hành, thức", style: .verse),
        SutraLine(text: "Diệc phục như thị", style: .verse),
        SutraLine(text: "Xá Lợi Tử", style: .verse),
        SutraLine(text: "Thị chư pháp không tướng", style: .verse),
        SutraLine(text: "Bất sanh, bất diệt", style: .verse),
        SutraLine(text: "Bất cấu, bất tịnh", style: .verse),
        SutraLine(text: "Bất tăng, bất giảm", style: .verse),
        SutraLine(text: "Thị cố không trung vô sắc", style: .verse),
        SutraLine(text: "Vô thọ, tưởng, hành, thức", style: .verse),
        SutraLine(text: "Vô nhãn, nhĩ, tỷ, thiệt, thân, ý", style: .verse),
        SutraLine(text: "Vô sắc, thanh, hương, vị, xúc, pháp", style: .verse),
        SutraLine(text: "Vô nhãn giới", style: .verse),
        SutraLine(text: "Nãi chí vô ý thức giới", style: .verse),
        SutraLine(text: "Vô vô minh, diệc vô vô minh tận", style: .verse),
        SutraLine(text: "Nãi chí vô lão tử", style: .verse),
        SutraLine(text: "Diệc vô lão tử tận", style: .verse),
        SutraLine(text: "Vô khổ, tập, diệt, đạo", style: .verse),
        SutraLine(text: "Vô trí, diệc vô đắc", style: .verse),
        SutraLine(text: "Dĩ vô sở đắc cố", style: .verse),
        SutraLine(text: "Bồ đề tát đỏa", style: .verse),
        SutraLine(text: "Y Bát nhã Ba la mật đa cố", style: .verse),
        SutraLine(text: "Tâm vô quái ngại", style: .verse),
        SutraLine(text: "Vô quái ngại cố, vô hữu khủng bố", style: .verse),
        SutraLine(text: "Viễn ly điên đảo mộng tưởng", style: .verse),
        SutraLine(text: "Cứu cánh Niết bàn", style: .verse),
        SutraLine(text: "Tam thế chư Phật", style: .verse),
        SutraLine(text: "Y Bát nhã Ba la mật đa cố", style: .verse),
        SutraLine(text: "Đắc A nậu đa la Tam miệu Tam bồ đề", style: .verse),
        SutraLine(text: "Cố tri Bát nhã Ba la mật đa", style: .verse),
        SutraLine(text: "Thị đại thần chú, thị đại minh chú", style: .verse),
        SutraLine(text: "Thị vô thượng chú, thị vô đẳng đẳng chú", style: .verse),
        SutraLine(text: "Năng trừ nhứt thiết khổ", style: .verse),
        SutraLine(text: "Chân thật bất hư", style: .verse),
        SutraLine(text: "Cố thuyết Bát nhã Ba la mật đa chú", style: .verse),
        SutraLine(text: "Tức thuyết chú viết", style: .verse),
        SutraLine(text: "Yết đế, yết đế", style: .invocation),
        SutraLine(text: "Ba la yết đế, ba la tăng yết đế", style: .invocation),
        SutraLine(text: "Bồ đề tát bà ha", style: .invocation),
        SutraLine(text: "Yết đế, yết đế", style: .invocation),
        SutraLine(text: "Ba la yết đế, ba la tăng yết đế", style: .invocation),
        SutraLine(text: "Bồ đề tát bà ha", style: .invocation),
        SutraLine(text: "Yết đế, yết đế", style: .invocation),
        SutraLine(text: "Ba la yết đế, ba la tăng yết đế", style: .invocation),
        SutraLine(text: "Bồ đề tát bà ha", style: .invocation)
    ]

    static let chuVangSanhLines: [SutraLine] = {
        let header: [SutraLine] = [
            SutraLine(text: "☸", style: .symbol),
            SutraLine(text: "Chú Vãng Sanh", style: .title),
            SutraLine(text: "Bạt Nhất Thiết Nghiệp Chướng Căn Bản", style: .title),
            SutraLine(text: "Đắc Sanh Tịnh Độ Đà La Ni", style: .title),
            SutraLine(text: "Nam Mô A Di Đà Phật", style: .invocation),
            SutraLine(text: "Nam Mô A Di Đà Phật", style: .invocation),
            SutraLine(text: "Nam Mô A Di Đà Phật", style: .invocation)
        ]
        let mantra: [SutraLine] = [
            SutraLine(text: "☸", style: .symbol),
            SutraLine(text: "Nam mô a di đa bà dạ", style: .verse),
            SutraLine(text: "Đa tha dà đa dạ", style: .verse),
            SutraLine(text: "Đa điệt dạ tha", style: .verse),
            SutraLine(text: "A di rị đô bà tỳ", style: .verse),
            SutraLine(text: "A di rị đa, tất đam bà tỳ", style: .verse),
            SutraLine(text: "A di rị đa, tì ca lan đế", style: .verse),
            SutraLine(text: "A di rị đa, tì ca lan đa", style: .verse),
            SutraLine(text: "Già di nị, già già na", style: .verse),
            SutraLine(text: "Chỉ đa ca lệ, sa bà ha", style: .verse)
        ]
        return header + mantra + mantra + mantra
    }()

    static let chuDuocSuLines: [SutraLine] = {
        let header: [SutraLine] = [
            SutraLine(text: "☸", style: .symbol),
            SutraLine(text: "Chú Dược Sư", style: .title),
            SutraLine(text: "Dược Sư Lưu Ly Quang Như Lai", style: .title),
            SutraLine(text: "Quán Đảnh Chân Ngôn", style: .title),
            SutraLine(text: "Nam Mô Dược Sư Lưu Ly Quang Vương Phật", style: .invocation),
            SutraLine(text: "Nam Mô Dược Sư Lưu Ly Quang Vương Phật", style: .invocation),
            SutraLine(text: "Nam Mô Dược Sư Lưu Ly Quang Vương Phật", style: .invocation)
        ]
        let mantra: [SutraLine] = [
            SutraLine(text: "☸", style: .symbol),
            SutraLine(text: "Nam mô bạt già phạt đế", style: .verse),
            SutraLine(text: "Bệ sát xả, lụ rô thích lưu ly", style: .verse),
            SutraLine(text: "Bát lặt bà, hắc ra xà giã", style: .verse),
            SutraLine(text: "Đát tha yết đa gia, a ra hát đế", style: .verse),
            SutraLine(text: "Tam miệu tam bột đà gia, đát điệt tha", style: .verse),
            SutraLine(text: "Án, bệ sát thệ, bệ sát thệ", style: .verse),
            SutraLine(text: "Bệ sát xã, tam một yết đế sa bà ha", style: .verse)
        ]
        return header + mantra + mantra + mantra
    }()

    static let niemPhatTuHoangLines: [SutraLine] = [
        SutraLine(text: "☸", style: .symbol),
        SutraLine(text: "Niệm Phật & Tứ Hoằng Thệ Nguyện", style: .title),
        SutraLine(text: "☸", style: .symbol),
        SutraLine(text: "Nam Mô Bổn Sư Thích Ca Mâu Ni Phật", style: .invocation),
        SutraLine(text: "Nam Mô Bổn Sư Thích Ca Mâu Ni Phật", style: .invocation),
        SutraLine(text: "Nam Mô Bổn Sư Thích Ca Mâu Ni Phật", style: .invocation),
        SutraLine(text: "Nam Mô A Di Đà Phật", style: .verse),
        SutraLine(text: "Nam Mô A Di Đà Phật", style: .verse),
        SutraLine(text: "Nam Mô A Di Đà Phật", style: .verse),
        SutraLine(text: "Nam Mô Đại Từ Đại Bi Quán Thế Âm Bồ Tát", style: .verse),
        SutraLine(text: "Nam Mô Đại Từ Đại Bi Quán Thế Âm Bồ Tát", style: .verse),
        SutraLine(text: "Nam Mô Đại Từ Đại Bi Quán Thế Âm Bồ Tát", style: .verse),
        SutraLine(text: "☸", style: .symbol),
        SutraLine(text: "Chúng sanh vô biên thệ nguyện độ", style: .verse),
        SutraLine(text: "Phiền não vô tận thệ nguyện đoạn", style: .verse),
        SutraLine(text: "Pháp môn vô lượng thệ nguyện học", style: .verse),
        SutraLine(text: "Phật đạo vô thượng thệ nguyện thành", style: .verse)
    ]
}
