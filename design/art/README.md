# 美術參考圖與設定稿（`design/art/`）

本資料夾存放「ㄅㄆㄇ冒險島」的視覺風格基準樣張與角色設定母檔，**僅供設計對照與後續生圖參考，不打包進 App**。本目錄受 [design/LICENSE](../LICENSE) 約束，不適用 repo 根目錄的 MIT 授權。

完整美術規格、生圖 prompt 模板與來源查核請見：
- 美術規格書：[docs/art/art-spec.md](../../docs/art/art-spec.md)
- 生圖 Prompt 模板：[docs/art/generation-prompts.md](../../docs/art/generation-prompts.md)
- 圖片來源與商用條款紀錄：[docs/art/provenance.md](../../docs/art/provenance.md)
- 注音版候選配圖清單：[docs/art/asset-inventory.md](../../docs/art/asset-inventory.md)

---

## 目前收錄的檔案

### 1. `style-a/` — 方向 A（扁平圓角）風格基準樣張

2026-10-03 由 Michael 選定的視覺方向基準，可在瀏覽器打開 [design/style-tile/index.html](../style-tile/index.html) 第 6 節檢視：

| 檔案 | 尺寸 | 用途說明 |
|---|---|---|
| `style-a/map.png` | 1086×1448 | 島嶼海岸線、樹木、雲朵與柔和色彩比例的風格參考（島上舊物件為轉型前樣張，注音版四島將依 `generation-prompts.md` 另行繪製） |
| `style-a/characters.png` | 1536×1024 | 點點（左）設定稿之原始參考圖；右側藍色魔術帽為轉型前已退役角色，注音版不使用 |
| `style-a/card.png` | 1254×1254 | 1:1 圖卡的粗圓外框、留白比例與溫和上色參考 |

### 2. `d1/` — 吉祥物「點點（DianDian）」設定稿

2026-10-03 核准造型、2026-12-20 確認商用條款通過，注音版沿用為學習夥伴吉祥物（皆為透明背景 PNG）：

| 檔案 | 尺寸 | 內容 |
|---|---|---|
| `d1/dian-turnaround.png` | 1774×887 | 點點正、側、背三視圖（珊瑚色圓身、頭頂小圓球天線、胸前黃色愛心燈） |
| `d1/dian-expressions.png` | 1536×1024 | 點點 4 種基礎表情：開心（左上）、好奇（右上）、指引（左下）、鼓勵（右下） |

### 3. `papercut/` — 紙雕小動物母檔

2026-12-27 由 Michael 選定，Created with Grok。洋紅底只為了去背，進 App 的是去背後的 PNG：

| 檔案 | 尺寸 | 內容 |
|---|---|---|
| `papercut/fox-sit.jpg` | 1024×1024 | 狐狸坐姿，找注音第一張卡 |
| `papercut/bear-sit.jpg` | 1024×1024 | 小熊坐姿，找注音第二張卡 |
| `papercut/owl-sit.jpg` | 1024×1024 | 貓頭鷹站姿，找注音第三張卡 |
| `papercut/fox-run.png` | 1024×1024 | 狐狸奔跑，合體時左邊的狐狸 |
| `papercut/bear-run.png` | 1024×1024 | 小熊奔跑，合體時右邊的小熊 |
| `papercut/fox-cheer.png` | 1024×1024 | 狐狸歡呼，完成頁左邊 |
| `papercut/bear-cheer.png` | 1024×1024 | 小熊歡呼，完成頁中間 |
| `papercut/owl-cheer.png` | 1024×1024 | 貓頭鷹歡呼，完成頁右邊 |

### 4. `papercut/stickers/` — 第一批紙雕貼紙母檔

2026-12-31 由 Grok 產生、Kaiyi 核准。洋紅底只為了去背；媽媽、出發、哥哥的底色偏桃紅。進 App 的是去背後的 600×600 透明 PNG：

| 檔案 | 尺寸 | 內容 |
|---|---|---|
| `papercut/stickers/sticker_bashi.jpg` | 1024×1024 | 巴士，第 1 站 |
| `papercut/stickers/sticker_huayuan.jpg` | 1024×1024 | 花園，第 1 站；母檔主體偏下，轉檔時重新置中 |
| `papercut/stickers/sticker_chedeng.jpg` | 1024×1024 | 車燈，第 1 站 |
| `papercut/stickers/sticker_laba.jpg` | 1024×1024 | 喇叭，第 2 站 |
| `papercut/stickers/sticker_heshui.jpg` | 1024×1024 | 喝水，第 2 站 |
| `papercut/stickers/sticker_shuidi.jpg` | 1024×1024 | 水滴，第 2 站 |
| `papercut/stickers/sticker_chufa.jpg` | 1024×1024 | 出發，第 2 站 |
| `papercut/stickers/sticker_mama.jpg` | 1024×1024 | 媽媽（狐狸家庭），第 3 站 |
| `papercut/stickers/sticker_tiqiu.jpg` | 1024×1024 | 踢球，第 3 站 |
| `papercut/stickers/sticker_gege.jpg` | 1024×1024 | 哥哥（狐狸家庭），第 3 站 |
| `papercut/stickers/sticker_shubao.jpg` | 1024×1024 | 書包，第 3 站；第 4 站共用 |
