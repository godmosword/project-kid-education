# ㄅㄆㄇ冒險島

給 3–8 歲孩子的 iOS 注音學習 App。孩子聽聲音、點卡片、把注音合起來，一站一站走完冒險島。不用帳號、不連網、沒有廣告。

<p>
  <img src="app/KidEducation/Assets.xcassets/char_fox_cheer.imageset/char_fox_cheer.png" alt="歡呼的紙雕狐狸" height="150">
  <img src="app/KidEducation/Assets.xcassets/char_bear_cheer.imageset/char_bear_cheer.png" alt="歡呼的紙雕小熊" height="150">
  <img src="app/KidEducation/Assets.xcassets/char_owl_cheer.imageset/char_owl_cheer.png" alt="歡呼的紙雕貓頭鷹" height="150">
</p>

**目前狀態：** 還沒上架，正在準備首版。十站和 37 個注音都已做好，剩下實機確認、發音驗收和送審資料。進度與待決事項見 [TODOS.md](TODOS.md)，做法見[首版計畫](docs/first-release-plan.md)。

## 怎麼玩

1. **選一站。** 打開 App 是冒險島地圖，十站都能直接點，不上鎖。第一個還沒玩完的站標著「玩這站」。
2. **找注音。** 聽聲音，從紙雕小動物拿的卡片裡點出聽到的注音，共 4 題。答錯會再唸一次並給提示。
3. **合體。** 先點左邊的聲母，再點右邊的韻母，兩隻小動物跑過來碰在一起，拼成一個音，也是 4 題。
4. **收貼紙。** 有些合體會變出貼紙，可以在地圖上的貼紙簿打開營地，自己擺放。

每局結束會依答錯次數給 1–3 顆星，重玩只會增加、不會減少。地圖右上角的「給大人」有玩法說明、每站學什麼和隱私權政策。十站的注音與合體列在[地圖功能檔](.claude/skills/verify-kideducation/references/features/station-map.md)。

## 語音與隱私

- 發音用裝置內建的台灣中文語音（`zh-TW`）。正式版要不要改用真人錄音還沒決定。
- App 不發出網路請求，不使用麥克風，也沒有第三方套件、分析或廣告工具。
- 學習進度和貼紙只存在這台裝置，不含姓名或年齡。完整說明見[隱私權政策草稿](docs/release/privacy-policy.md)。

## 在模擬器執行

需要 Mac、Xcode 16 以上，以及 [XcodeGen](https://github.com/yonaskolb/XcodeGen)（`brew install xcodegen`；CI 固定用 2.49.1）。最低支援 iOS 17，首版只做 iPhone 直向。

```bash
cd app
xcodegen generate
open KidEducation.xcodeproj
```

在 Xcode 選一台 iPhone 模擬器，按 Run（⌘R）。

`.xcodeproj` 是產生出來的，不進 git。要改專案設定，請改 `app/project.yml` 再重跑 `xcodegen generate`。模擬器或手機沒有中文（台灣）語音時，題目會改用文字顯示。

## 測試與檢查

以下指令都從 repo 根目錄執行。

**App 單元測試**（模擬器名稱換成你有的）：

```bash
(cd app && xcodegen generate)
xcodebuild -project app/KidEducation.xcodeproj -scheme KidEducation \
  -destination 'platform=iOS Simulator,name=iPhone 17e' \
  test -skip-testing:KidEducationUITests
```

**課程內容驗證：**

```bash
python3 -m venv pipeline/.venv
pipeline/.venv/bin/pip install -r pipeline/requirements.txt
pipeline/.venv/bin/python pipeline/validate_content.py
pipeline/.venv/bin/python pipeline/validate_content.py --fixtures
```

**驗證工具自己的測試：**

```bash
python3 -m unittest discover .claude/skills/verify-kideducation/tests
```

GitHub Actions 有三個流程：

| 流程 | 什麼時候跑 | 做什麼 |
|---|---|---|
| [`app`](.github/workflows/app.yml) | 每個 PR 和 `main` | 建置 App、跑單元測試和驗證工具測試；只改文件時略過 App 部分 |
| [`content`](.github/workflows/content.yml) | 每個 PR 和 `main` | 驗證課程 JSON 和正反例 |
| [`playthrough`](.github/workflows/playthrough.yml) | 手動執行，或 PR 加上 `playthrough` 標籤 | 在模擬器玩過十站並錄影，約 40 分鐘；影片沒有聲音 |

## 目錄

| 路徑 | 內容 |
|---|---|
| [`app/`](app) | SwiftUI App、單元測試、UI 流程測試 |
| [`content/`](content/README.md) | 課程 JSON 與 JSON Schema，課程內容只改這裡 |
| [`pipeline/`](pipeline) | 課程內容的離線驗證（Python） |
| [`design/`](design) | 設計 token、原圖與參考稿，不打包進 App |
| [`docs/`](docs) | 計畫、美術規格、送審與隱私文件 |
| [`.claude/skills/verify-kideducation/`](.claude/skills/verify-kideducation/SKILL.md) | 在模擬器操作 App、錄證據的工具，以及每個功能的說明 |

要新增一站，先看 [content/README.md](content/README.md)。

## 參與開發

- 動手前先讀 [AGENTS.md](AGENTS.md)：所有改動走分支和草稿 PR，合併由 Michael 決定。
- 風險分級與審查方式見 [docs/AGENT-WORKFLOW.md](docs/AGENT-WORKFLOW.md)。
- 改到畫面的 PR 要附模擬器證據，放在公開的[證據 repo](https://github.com/godmosword/project-kid-education-evidence)，並照 [docs/KID-DESIGN-REVIEW.md](docs/KID-DESIGN-REVIEW.md) 檢查孩子看不看得懂。

專案、Target、Scheme 和 Swift Module 都叫 `KidEducation`，Bundle ID 是 `com.godmosword.kideducation`。

## 授權

這個 repo 不是全部都採 MIT：

| 範圍 | 授權 |
|---|---|
| `app/`、`pipeline/`、`content/schema/`、`.claude/`、`.github/` 的程式碼 | [MIT](LICENSE) |
| `content/zhuyin/`、`content/episodes/`、`design/`、`docs/` | 保留所有權利，見 [content](content/LICENSE)、[design](design/LICENSE)、[docs](docs/LICENSE) 的 LICENSE |
| `app/KidEducation/Fonts/` 的 jf open 粉圓 | SIL OFL 1.1，全文在同一個資料夾 |

插圖：Created with Grok。圖片的來源與條款紀錄見 [docs/art/provenance.md](docs/art/provenance.md)，商用許可還在確認。
