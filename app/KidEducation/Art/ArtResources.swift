import SwiftUI
import UIKit

/// 正式美術資源的中央清單與唯一載入點（Asset Catalog）。
///
/// M1 注音課程先用大字注音卡，還沒有例字圖；清單先留空，之後補圖時再列入。
/// `migrated` ＋ `pending` 必須剛好等於課程 JSON 用到的 `image` key（`AssetCatalogTests.swift` 會比對）。
enum ArtResources {
    /// 內容 JSON（`image` 欄位）用到的 key。
    enum Content {
        /// 已核准並遷移到 Asset Catalog 的 key。
        static let migrated: Set<String> = []

        /// 還沒定稿、暫時用中性色塊的 key。
        static let pending: Set<String> = [
            "car_ambulance_anan", "car_tricycle", "car_excavator_dongdong", "car_bus_blue", "car_racer_red",
            "prop_lunzi", "prop_niba", "prop_shengzi", "prop_chanzi", "prop_chedeng", "prop_huayuan",
        ]

        /// 內容用到的全部 key（已遷移＋待製作）。
        static let all: Set<String> = migrated.union(pending)
    }

    /// 不在內容 JSON 裡、執行期才會用到的圖（吉祥物「點點」與紙雕小動物）。
    /// 貼紙圖只登錄在 `SummonCatalog.available`，不要加進 `Content.migrated` 或 `Content.pending`。
    static let runtime: Set<String> = Set(["char_diandian", "char_diandian_cheer"] + cardAnimals + mergeRunners + cheerAnimals)
        .union(SummonCatalog.available)

    /// 找注音的卡片動物，由第一張卡到第三張卡。
    /// 「狐」是ㄏ開頭、「貓」是ㄇ開頭，所以ㄏ一定在第一張；三張卡時ㄇ在第三張。順序不要改。
    static let cardAnimals = ["char_fox_sit", "char_bear_sit", "char_owl_sit"]

    /// 合體時拿著空白紙卡奔跑：狐狸向右、小熊向左。
    static let mergeRunners = [MergeAnimal.initial.running, MergeAnimal.final.running]

    /// 完成頁由左到右歡呼的動物。
    static let cheerAnimals = ["char_fox_cheer", "char_bear_cheer", "char_owl_cheer"]

    /// 從 Asset Catalog 取圖；查不到就是 `nil`，由呼叫端決定退路（不顯示空白、也不顯示 key）。
    static func image(named key: String, in bundle: Bundle = .main) -> UIImage? {
        UIImage(named: key, in: bundle, compatibleWith: nil)
    }
}

/// 編譯後的 bundle 素材完整性檢查：清單上「應該存在」的 key 是不是真的解得出來。
/// bundle 與清單都可注入，測試才能驗缺圖會被點名（正式資源還沒有時，注入清單是唯一能證明檢查有效的方式）。
struct ArtCatalogAudit {
    let bundle: Bundle
    let migratedContentKeys: Set<String>
    let runtimeKeys: Set<String>

    init(bundle: Bundle = .main,
         migratedContentKeys: Set<String> = ArtResources.Content.migrated,
         runtimeKeys: Set<String> = ArtResources.runtime) {
        self.bundle = bundle
        self.migratedContentKeys = migratedContentKeys
        self.runtimeKeys = runtimeKeys
    }

    /// 清單上解不出來的 key，排序後回傳（失敗訊息要點得出缺哪一張）。
    var missingKeys: [String] {
        migratedContentKeys.union(runtimeKeys)
            .filter { ArtResources.image(named: $0, in: bundle) == nil }
            .sorted()
    }

    /// 清單上解得出來的 key（正面確認檢查真的在解圖，不是因為清單空的才通過）。
    var decodableKeys: [String] {
        migratedContentKeys.union(runtimeKeys)
            .filter { ArtResources.image(named: $0, in: bundle) != nil }
            .sorted()
    }
}

/// 清單與內容 JSON 的對照：`migrated` ＋ `pending` 要剛好等於內容用到的 `image` key。
/// 兩邊都可注入，測試才能同時驗「現在是乾淨的」和「漏列或拼錯真的會被抓出來」。
struct ArtRegistryAudit {
    /// 內容用到、清單沒列（新 key，或清單把名字拼錯）。
    let missingFromRegistry: [String]
    /// 清單列了、內容沒用到（過期的 key，或清單把名字拼錯）。
    let notInContent: [String]

    init(contentKeys: Set<String>, registryKeys: Set<String> = ArtResources.Content.all) {
        missingFromRegistry = contentKeys.subtracting(registryKeys).sorted()
        notInContent = registryKeys.subtracting(contentKeys).sorted()
    }

    var isClean: Bool { missingFromRegistry.isEmpty && notInContent.isEmpty }
}
