import Foundation

/// 合體成功後的演出類型。PR 2 才會依這個值播放動畫。
enum SummonMotion: String, Codable, CaseIterable, Sendable {
    case drive
    case fly
    case bounce
    case pop
}

/// 一個合體例詞對應的貼紙。貼紙 id 同時是 Asset Catalog 名稱。
struct SummonEntry: Equatable, Sendable {
    let wordID: String
    let stickerID: String
    let text: String
    let motion: SummonMotion
}

/// 合體例詞 → 貼紙圖名。清單是固定陣列，課程新增詞時測試會發現沒同步。
enum SummonCatalog {
    /// pipeline/validate_content.py 會讀取這一行，必須保持單行
    static let available: Set<String> = ["sticker_bashi", "sticker_huayuan", "sticker_chedeng", "sticker_laba", "sticker_heshui", "sticker_shuidi", "sticker_chufa", "sticker_mama", "sticker_tiqiu", "sticker_gege", "sticker_shubao"]

    /// 詞 id 必須符合 w_ 後接一個以上的小寫英數片段，片段之間只能有一個底線。
    /// 例如 w_bashi -> sticker_bashi；不符合就回傳 nil。
    static func stickerID(forWordID wordID: String) -> String? {
        guard let remainder = remainder(after: "w_", in: wordID), isValidRemainder(remainder) else {
            return nil
        }
        return "sticker_" + remainder
    }

    /// sticker_ 後接同樣格式。
    static func isValidStickerID(_ stickerID: String) -> Bool {
        guard let remainder = remainder(after: "sticker_", in: stickerID) else { return false }
        return isValidRemainder(remainder)
    }

    /// 全部 36 個詞，依第一次出現的站與題目排序。重複詞只列第一次。
    static let entries: [SummonEntry] = [
        SummonEntry(wordID: "w_bashi", stickerID: "sticker_bashi", text: "巴士", motion: .drive),
        SummonEntry(wordID: "w_huayuan", stickerID: "sticker_huayuan", text: "花園", motion: .pop),
        SummonEntry(wordID: "w_chedeng", stickerID: "sticker_chedeng", text: "車燈", motion: .pop),
        SummonEntry(wordID: "w_laba", stickerID: "sticker_laba", text: "喇叭", motion: .bounce),
        SummonEntry(wordID: "w_heshui", stickerID: "sticker_heshui", text: "喝水", motion: .bounce),
        SummonEntry(wordID: "w_shuidi", stickerID: "sticker_shuidi", text: "水滴", motion: .bounce),
        SummonEntry(wordID: "w_chufa", stickerID: "sticker_chufa", text: "出發", motion: .drive),
        SummonEntry(wordID: "w_mama", stickerID: "sticker_mama", text: "媽媽", motion: .pop),
        SummonEntry(wordID: "w_tiqiu", stickerID: "sticker_tiqiu", text: "踢球", motion: .bounce),
        SummonEntry(wordID: "w_gege", stickerID: "sticker_gege", text: "哥哥", motion: .pop),
        SummonEntry(wordID: "w_shubao", stickerID: "sticker_shubao", text: "書包", motion: .bounce),
        SummonEntry(wordID: "w_paishou", stickerID: "sticker_paishou", text: "拍手", motion: .pop),
        SummonEntry(wordID: "w_kaimen", stickerID: "sticker_kaimen", text: "開門", motion: .pop),
        SummonEntry(wordID: "w_gaoshan", stickerID: "sticker_gaoshan", text: "高山", motion: .pop),
        SummonEntry(wordID: "w_feiji", stickerID: "sticker_feiji", text: "飛機", motion: .fly),
        SummonEntry(wordID: "w_lashou", stickerID: "sticker_lashou", text: "拉手", motion: .pop),
        SummonEntry(wordID: "w_beizi", stickerID: "sticker_beizi", text: "杯子", motion: .pop),
        SummonEntry(wordID: "w_gongji", stickerID: "sticker_gongji", text: "公雞", motion: .pop),
        SummonEntry(wordID: "w_shouhao", stickerID: "sticker_shouhao", text: "收好", motion: .pop),
        SummonEntry(wordID: "w_nieniantu", stickerID: "sticker_nieniantu", text: "捏黏土", motion: .pop),
        SummonEntry(wordID: "w_jieqiu", stickerID: "sticker_jieqiu", text: "接球", motion: .pop),
        SummonEntry(wordID: "w_qige", stickerID: "sticker_qige", text: "七個", motion: .pop),
        SummonEntry(wordID: "w_xigua", stickerID: "sticker_xigua", text: "西瓜", motion: .pop),
        SummonEntry(wordID: "w_hetang", stickerID: "sticker_hetang", text: "喝湯", motion: .pop),
        SummonEntry(wordID: "w_aixin", stickerID: "sticker_aixin", text: "愛心", motion: .pop),
        SummonEntry(wordID: "w_xiaozhu", stickerID: "sticker_xiaozhu", text: "小豬", motion: .pop),
        SummonEntry(wordID: "w_shanpo", stickerID: "sticker_shanpo", text: "山坡", motion: .pop),
        SummonEntry(wordID: "w_zangshou", stickerID: "sticker_zangshou", text: "髒手", motion: .pop),
        SummonEntry(wordID: "w_fengche", stickerID: "sticker_fengche", text: "風車", motion: .pop),
        SummonEntry(wordID: "w_rengqiu", stickerID: "sticker_rengqiu", text: "扔球", motion: .pop),
        SummonEntry(wordID: "w_caimi", stickerID: "sticker_caimi", text: "猜謎", motion: .pop),
        SummonEntry(wordID: "w_ticao", stickerID: "sticker_ticao", text: "體操", motion: .pop),
        SummonEntry(wordID: "w_xuezi", stickerID: "sticker_xuezi", text: "靴子", motion: .pop),
        SummonEntry(wordID: "w_sange", stickerID: "sticker_sange", text: "三個", motion: .pop),
        SummonEntry(wordID: "w_songshu", stickerID: "sticker_songshu", text: "松鼠", motion: .pop),
        SummonEntry(wordID: "w_xing1xing5", stickerID: "sticker_xing1xing5", text: "星星", motion: .pop),
    ]

    static let knownStickerIDs: Set<String> = Set(entries.map(\.stickerID))

    static func entry(forWordID wordID: String) -> SummonEntry? {
        entriesByWordID[wordID]
    }

    static func entry(forStickerID stickerID: String) -> SummonEntry? {
        entriesByStickerID[stickerID]
    }

    /// 這題在資料上對應的貼紙；不看圖片是否入庫。
    static func entry(for round: MergeRound, in episode: Episode) -> SummonEntry? {
        guard let wordID = round.word, episode.word(id: wordID) != nil else { return nil }
        return entry(forWordID: wordID)
    }

    /// 這題目前可以演出並收集的貼紙；沒有詞、詞不存在、清單沒有、圖未入庫都回傳 nil。
    static func availableSticker(for round: MergeRound, in episode: Episode,
                                 available: Set<String> = SummonCatalog.available) -> String? {
        guard let stickerID = entry(for: round, in: episode)?.stickerID, available.contains(stickerID) else {
            return nil
        }
        return stickerID
    }

    private static let entriesByWordID: [String: SummonEntry] = Dictionary(
        uniqueKeysWithValues: entries.map { ($0.wordID, $0) }
    )

    private static let entriesByStickerID: [String: SummonEntry] = Dictionary(
        uniqueKeysWithValues: entries.map { ($0.stickerID, $0) }
    )

    private static func remainder(after prefix: String, in value: String) -> String? {
        guard value.hasPrefix(prefix) else { return nil }
        return String(value.dropFirst(prefix.count))
    }

    /// 直接檢查 UTF-8，避免正規表示式把結尾換行當成合法，或接受非 ASCII 字元。
    private static func isValidRemainder(_ remainder: String) -> Bool {
        let bytes = Array(remainder.utf8)
        guard !bytes.isEmpty else { return false }
        var index = 0
        while index < bytes.count {
            let start = index
            while index < bytes.count, isASCIILetterOrDigit(bytes[index]) {
                index += 1
            }
            if index == start { return false }
            if index == bytes.count { return true }
            if bytes[index] != UInt8(ascii: "_") { return false }
            index += 1
            if index == bytes.count { return false }
        }
        return true
    }

    private static func isASCIILetterOrDigit(_ byte: UInt8) -> Bool {
        (byte >= UInt8(ascii: "a") && byte <= UInt8(ascii: "z"))
            || (byte >= UInt8(ascii: "0") && byte <= UInt8(ascii: "9"))
    }
}
