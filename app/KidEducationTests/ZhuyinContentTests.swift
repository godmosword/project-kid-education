import Foundation
import Testing
@testable import KidEducation

enum RepoContent {
    static let directory = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("content/zhuyin")

    static let episodesDirectory = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("content/episodes")

    static func catalog() throws -> ZhuyinCatalog { try ContentLoader.loadCatalog(directory: directory) }

    static func episodes() throws -> EpisodeCatalog {
        try ContentLoader.loadEpisodes(directory: episodesDirectory, catalog: try catalog())
    }
}

@Suite("注音字典")
struct ZhuyinContentTests {
    @Test("37 個注音符號完整：21 聲母、3 介音、13 韻母")
    func thirtySevenSymbols() throws {
        let catalog = try RepoContent.catalog()
        #expect(catalog.symbols.count == 37)
        #expect(catalog.symbols.map(\.symbol) == ContentLoader.expectedGlyphs)
        #expect(catalog.symbols.filter { $0.group == .initial }.count == 21)
        #expect(catalog.symbols.filter { $0.group == .medial }.count == 3)
        #expect(catalog.symbols.filter { $0.group == .final }.count == 13)
        #expect(catalog.tones.map(\.tone) == [1, 2, 3, 4, 5])
        #expect(catalog.symbols.allSatisfy { !$0.ttsText.isEmpty && PronunciationAudioKey.isValid($0.audioKey) })
    }

    @Test("App 內打包的注音字典和 repo 一致")
    func bundledMatchesRepo() throws {
        #expect(try ContentLoader.bundledCatalog() == RepoContent.catalog())
    }

    @Test("缺少符號或結合韻引用不存在的 id 會失敗")
    func rejectsBrokenCatalog() throws {
        let catalog = try RepoContent.catalog()
        func broken(symbols: [ZhuyinSymbol], compounds: [ZhuyinCompound]) -> ZhuyinCatalog {
            ZhuyinCatalog(kind: catalog.kind, schemaVersion: catalog.schemaVersion, symbols: symbols,
                          tones: catalog.tones, compounds: compounds)
        }
        #expect(throws: ContentError.self) {
            try ZhuyinContractCheck.verify(broken(symbols: Array(catalog.symbols.dropLast()), compounds: catalog.compounds))
        }
        let stray = ZhuyinCompound(id: "cmp_x", text: "ㄧㄚ", parts: ["sym_i", "sym_missing"], audioKey: "zhuyin_x",
                                   ttsText: "鴨", exampleWord: "鴨子")
        #expect(throws: ContentError.self) {
            try ZhuyinContractCheck.verify(broken(symbols: catalog.symbols, compounds: [stray]))
        }
    }

    @Test("資料夾裡沒有 symbols.json 會失敗")
    func rejectsMissingCatalog() {
        #expect(throws: ContentError.self) { try ContentLoader.loadCatalog(directory: RepoContent.episodesDirectory) }
    }
}
