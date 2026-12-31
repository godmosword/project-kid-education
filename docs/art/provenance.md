# 圖片來源與授權紀錄（Provenance）

每一張存放在 `design/art/` 的風格基準圖、角色設定稿，以及未來進入 `app/KidEducation/Assets.xcassets` 的正式圖，都必須在本檔逐筆登錄來源、完整 prompt、SHA-256、核准人與商用條款狀態。上架 App Store 審核或查驗版權時，以本檔為準。美術規範見 [art-spec.md](art-spec.md)。

---

## 1. 生圖工具商用條款查核紀錄

### 1.1 OpenAI

**2026-10-04 商用條款查核（2026-12-20 Michael 確認通過）。**  
工具：OpenAI 生圖（本 repo 原始紀錄為 `built-in image_gen`／`built-in image_gen via Codex (codex exec)`，未綁定單一子模型名稱）。同一天查核兩份皆自 2026-01-01 生效之合約：[Individual Terms of Use](https://openai.com/policies/row-terms-of-use/) 與 [API／Business Services Agreement](https://openai.com/policies/business-terms/) 第 4.1、4.4 節。無論圖像產自個人端或商業／API 端，兩份條款皆在法律允許範圍內將 Output 權利讓與使用者：

- **(a) 權利範圍**：Output 權利的讓與僅在適用法律允許之範圍內成立，並非著作權登記或獨特性之保證；商業協議除 Services 賠償條款外不另保證不侵權，且該賠償條款不使生成圖像因此自動取得著作權保護。
- **(b) 非獨特性**：Output 可能與其他使用者生成之結果相似或不具獨特性（見個人條款及商業協議第 4.4 節）。
- **(c) 揭露義務**：**不得將生成圖像對外宣稱為人類繪製或手繪**（不得把 Output 表示為 human-generated）。

所有用於兒童教育產品之生成內容仍須持續遵守工具方 Usage Policies 與本專案 [art-spec.md](art-spec.md) 第 2 節生圖紅線。若後續階段改用其他生圖工具或工具方更新服務條款，須在本節補登查核日期與條款連結後始得將圖片納入 App。

### 1.2 Grok（紙雕小動物用）

**2026-12-27 查核；圖片進 App 前還要 Michael 確認。** x.ai 的條款頁現在會轉到 spacexsi.com。

- **權利**：[條款](https://spacexsi.com/legal/terms-of-service)（2026-10-27 更新）寫明，在法律允許範圍內 Output 的權利歸使用者。[說明頁](https://spacexsi.com/legal/faq)寫可以商用。
- **標示來源**：條款要求依[品牌準則](https://spacexsi.com/legal/brand-guidelines)標示。做法是在地圖最下面和 App Store 說明寫來源標示，不使用商標圖，也不做連結。第一批貼紙入庫後，地圖與「給大人」改寫成「插圖：Created with Grok」，待 Kaiyi 確認；App Store 說明同步前仍以本檔與送審清單為準。
- **未確認**：條款同一句也寫「取得許可」，但沒有列出申請方式。上架前要弄清楚。
- **企業條款**：上面是個人用戶條款，它另外寫開發者和企業適用[企業條款](https://x.ai/legal/terms-of-service-enterprise)（2026-10-27 更新，用 API 屬於這一份）。企業條款寫明 Output 全部歸客戶，查核時沒看到標示來源或取得許可的要求，但客戶要自行負責侵權等風險。正式圖若改用 API 產生，就能避開上面那點。
- 八張紙雕小動物都由 Michael 用個人帳號的 Grok bot 產生（2026-12-27 確認），所以適用個人用戶條款，畫面和 App Store 說明要保留來源標示。Michael 決定不另外記錄模型名稱。
- 不得對外宣稱是人類繪製。

---

## 2. 沿用自轉型前之已取回素材（共 5 張）

以下 5 張圖於 2026-12-25 自 git 歷史（`40d8acd^`）原封取回至 `design/art/`，檔案位元組與原始 `generation-log.json` 之 SHA-256 完全一致。轉型前專屬於 AI 教學主題的角色「猜猜帽」與舊單元內容圖均不取回（僅 `style-a/characters.png` 因作為點點設定稿的原始參考圖而保留樣張，不進 App）。

| 檔案路徑 | 尺寸 | 工具 | 生圖日期 | 參考圖 | 核准與商用條款狀態 |
|---|---|---|---|---|---|
| `design/art/style-a/map.png` | 1086×1448 | `built-in image_gen` | 2026-10-03 | 無 | 2026-10-03 Michael 選定方向 A 風格基準（選風樣張，不進 App） |
| `design/art/style-a/characters.png` | 1536×1024 | `built-in image_gen` | 2026-10-03 | 無 | 2026-10-03 Michael 選定方向 A 風格基準；作為點點設定稿之原始參考圖保留（含已退役舊角色，不進 App） |
| `design/art/style-a/card.png` | 1254×1254 | `built-in image_gen` | 2026-10-03 | 無 | 2026-10-03 Michael 選定方向 A 風格基準（選風樣張，不進 App） |
| `design/art/d1/dian-turnaround.png` | 1774×887 | `built-in image_gen via Codex (codex exec)` | 2026-10-03 | `design/art/style-a/characters.png` | 風格與造型 2026-10-03 Michael 核准、商用條款 2026-12-20 確認通過；注音版沿用 |
| `design/art/d1/dian-expressions.png` | 1536×1024 | `built-in image_gen via Codex (codex exec)` | 2026-10-03 | `design/art/style-a/characters.png` | 風格與造型 2026-10-03 Michael 核准、商用條款 2026-12-20 確認通過；注音版沿用 |

---

## 3. App 執行期衍生素材與新製素材登錄表

### 3.1 App 執行期衍生檔（由已核准設定稿裁切縮放，非另一次生圖）

以下檔案由母檔處理而成，皆以預乘透明度（premultiplied alpha）Lanczos 縮放、四周保留 8 px 透明邊、縮至高 600 px 產出，登入 `ArtResources.runtime`：

| App key | 檔案路徑 | 尺寸 | SHA-256 | 來源母檔 | 接入階段與說明 |
|---|---|---|---|---|---|
| `char_diandian` | `app/KidEducation/Assets.xcassets/char_diandian.imageset/char_diandian.png` | 478×600 | `d09f03348d99f5b882a34d1a0df6181235908b86d92dbb5b80795a2cfdb140d0` | `design/art/d1/dian-turnaround.png` 正面 | 第二階段接入 `SpeechBubble` 旁白夥伴頭像（沿用 `40d8acd^` 既有裁切檔） |
| `char_diandian_cheer` | `app/KidEducation/Assets.xcassets/char_diandian_cheer.imageset/char_diandian_cheer.png` | 592×600 | `401798d291a6f397570c701d0a6db030f4a25fda0cbaa5656ded129f362c4237` | `design/art/d1/dian-expressions.png` 左上歡呼表情 | 第二階段接入 `CelebrationView` 過關慶祝主圖 |
| `char_fox_sit` | `app/KidEducation/Assets.xcassets/char_fox_sit.imageset/char_fox_sit.png` | 482×600 | `b4e11a63f83082abe9119a8d5251ddd8c05a4b9b549915c98de2109f9d06caa2` | `design/art/papercut/fox-sit.jpg` | 找注音卡片的狐狸；去掉洋紅底與投影，縮至高 600 px |
| `char_bear_sit` | `app/KidEducation/Assets.xcassets/char_bear_sit.imageset/char_bear_sit.png` | 435×600 | `4dc99c0b159c219ef3c720e48b340d073f938554e490d727d06697ebf7e1b4c1` | `design/art/papercut/bear-sit.jpg` | 找注音卡片的小熊；去掉洋紅底與投影，縮至高 600 px |
| `char_owl_sit` | `app/KidEducation/Assets.xcassets/char_owl_sit.imageset/char_owl_sit.png` | 444×600 | `7aaa7cd2cc79d9b11c37867a48fc57dbaaf73564281930276fe31395fc282420` | `design/art/papercut/owl-sit.jpg` | 找注音卡片的貓頭鷹；去掉洋紅底與投影，縮至高 600 px |
| `char_fox_run` | `app/KidEducation/Assets.xcassets/char_fox_run.imageset/char_fox_run.png` | 690×600 | `aa9cb61621dfcf8e66b38f519db4175900d526833e51ea8d9c469896627251b8` | `design/art/papercut/fox-run.png` | 合體時左邊的狐狸；去掉洋紅底與投影，縮至高 600 px |
| `char_bear_run` | `app/KidEducation/Assets.xcassets/char_bear_run.imageset/char_bear_run.png` | 534×600 | `eb3a91c351d73309d6a2049261fa7a0621ca433f59f3b6b4a3f0abdf8ca919c1` | `design/art/papercut/bear-run.png` | 合體時右邊的小熊；去掉洋紅底與投影，縮至高 600 px。2026-12-29 用程式把手上的紙卡往下加長 76 px（沿用原圖的紙紋，不是另一次生圖），兩個注音才能直排 |
| `char_fox_cheer` | `app/KidEducation/Assets.xcassets/char_fox_cheer.imageset/char_fox_cheer.png` | 501×600 | `c93151013a56e733efc176de5811a25b9b422ddcbe22740a15773193c7121530` | `design/art/papercut/fox-cheer.png` | 完成頁左邊；去掉洋紅底與投影，縮至高 600 px |
| `char_bear_cheer` | `app/KidEducation/Assets.xcassets/char_bear_cheer.imageset/char_bear_cheer.png` | 503×600 | `fa42a1b34640b1f9ab19f13e9c7f9945ea563cc39aa28f123bd04193362f48e6` | `design/art/papercut/bear-cheer.png` | 完成頁中間；去掉洋紅底與投影，縮至高 600 px |
| `char_owl_cheer` | `app/KidEducation/Assets.xcassets/char_owl_cheer.imageset/char_owl_cheer.png` | 681×600 | `0a031fd095c2f0c4f711300e8827574f4cb48c620abbeea874a9e97f0e5388ad` | `design/art/papercut/owl-cheer.png` | 完成頁右邊；去掉洋紅底與投影，縮至高 600 px |
| `sticker_bashi` | `app/KidEducation/Assets.xcassets/sticker_bashi.imageset/sticker_bashi.png` | 600×600 | `5224c7ed6f92b515a113276e1dbeddab28b29a7f2bae243a5876b818eb9000c9` | `design/art/papercut/stickers/sticker_bashi.jpg` | 合體召喚貼紙「巴士」；去掉洋紅底與投影，置中放入 600×600 畫布，四周至少 8 px 透明邊 |
| `sticker_huayuan` | `app/KidEducation/Assets.xcassets/sticker_huayuan.imageset/sticker_huayuan.png` | 600×600 | `be3ededdb20239ff2e23230640e53a7eef1dbb451f8e57b6d431044cadfe584a` | `design/art/papercut/stickers/sticker_huayuan.jpg` | 合體召喚貼紙「花園」；去掉洋紅底與投影，置中放入 600×600 畫布，四周至少 8 px 透明邊 |
| `sticker_chedeng` | `app/KidEducation/Assets.xcassets/sticker_chedeng.imageset/sticker_chedeng.png` | 600×600 | `bb2f51a26e34579e82ea484484a3cc5f6cd47e8b4b393352419212362ec06216` | `design/art/papercut/stickers/sticker_chedeng.jpg` | 合體召喚貼紙「車燈」；去掉洋紅底與投影，置中放入 600×600 畫布，四周至少 8 px 透明邊 |
| `sticker_laba` | `app/KidEducation/Assets.xcassets/sticker_laba.imageset/sticker_laba.png` | 600×600 | `58d4ce4ef805a35d0f1e467045312ed0cc5873be40436d75e32c0ed4d40934af` | `design/art/papercut/stickers/sticker_laba.jpg` | 合體召喚貼紙「喇叭」；去掉洋紅底與投影，置中放入 600×600 畫布，四周至少 8 px 透明邊 |
| `sticker_heshui` | `app/KidEducation/Assets.xcassets/sticker_heshui.imageset/sticker_heshui.png` | 600×600 | `5d67737c3d5573153d05fc635c433541f94c9c5061846da9a359ce39d2effe65` | `design/art/papercut/stickers/sticker_heshui.jpg` | 合體召喚貼紙「喝水」；去掉洋紅底與投影，置中放入 600×600 畫布，四周至少 8 px 透明邊 |
| `sticker_shuidi` | `app/KidEducation/Assets.xcassets/sticker_shuidi.imageset/sticker_shuidi.png` | 600×600 | `ccf55fc25d61ff77c92a91acb270ce04cdcf7e261867ea398b57995011da4096` | `design/art/papercut/stickers/sticker_shuidi.jpg` | 合體召喚貼紙「水滴」；去掉洋紅底與投影，置中放入 600×600 畫布，四周至少 8 px 透明邊 |
| `sticker_chufa` | `app/KidEducation/Assets.xcassets/sticker_chufa.imageset/sticker_chufa.png` | 600×600 | `b313ba74a5f0df7fc7b315bf5a47f5dada131cadfc0a836de10fcd49aada4411` | `design/art/papercut/stickers/sticker_chufa.jpg` | 合體召喚貼紙「出發」；去掉洋紅底與投影，置中放入 600×600 畫布，四周至少 8 px 透明邊 |
| `sticker_mama` | `app/KidEducation/Assets.xcassets/sticker_mama.imageset/sticker_mama.png` | 600×600 | `eeb15ca4520f788874b4b67da5c7e288c2ee10fdb5334461afd9eeef4996fb72` | `design/art/papercut/stickers/sticker_mama.jpg` | 合體召喚貼紙「媽媽」；去掉洋紅底與投影，置中放入 600×600 畫布，四周至少 8 px 透明邊 |
| `sticker_tiqiu` | `app/KidEducation/Assets.xcassets/sticker_tiqiu.imageset/sticker_tiqiu.png` | 600×600 | `af987fec26b508534eeab27003dba05711916ec3b7ac0cda07540a9105383b61` | `design/art/papercut/stickers/sticker_tiqiu.jpg` | 合體召喚貼紙「踢球」；去掉洋紅底與投影，置中放入 600×600 畫布，四周至少 8 px 透明邊 |
| `sticker_gege` | `app/KidEducation/Assets.xcassets/sticker_gege.imageset/sticker_gege.png` | 600×600 | `ecd0ec25d8c0d4d8e7de712838d8d9e4c78eab85f73e8baa7ed4c14e88a5732c` | `design/art/papercut/stickers/sticker_gege.jpg` | 合體召喚貼紙「哥哥」；去掉洋紅底與投影，置中放入 600×600 畫布，四周至少 8 px 透明邊 |
| `sticker_shubao` | `app/KidEducation/Assets.xcassets/sticker_shubao.imageset/sticker_shubao.png` | 600×600 | `eaef8c395c6b06b0967c84f64a6b95a406994d8e95cc5c89d3c3db630f36a9fa` | `design/art/papercut/stickers/sticker_shubao.jpg` | 合體召喚貼紙「書包」；去掉洋紅底與投影，置中放入 600×600 畫布，四周至少 8 px 透明邊 |

### 3.1.1 App 圖示

| App key | 檔案路徑 | 尺寸 | SHA-256 | 來源 | 核准與條款 |
|---|---|---|---|---|---|
| `AppIcon` | `app/KidEducation/Assets.xcassets/AppIcon.appiconset/AppIcon.png` | 1024×1024，不透明 | `0137e6859b9075f112c149ace28dc01aa3db92f98f512f57fca7a5bb688a25af` | 程式合成：`char_fox_sit` 加上程式畫的卡片、山丘，以及 jf open 粉圓 2.1（SIL OFL 1.1）的 ㄅ | 2026-12-28 Michael 從三款中選定。狐狸沿用 1.2 節的條款，正式上架前要解決；狐狸圖若更換，圖示要跟著重做 |

### 3.2 注音版新生成圖片（待第三至第五階段填入）

紙雕小動物的母檔如下，完整 prompt 在第 5 節。內容 JSON 的配圖仍未製作（`ArtResources.Content.migrated` 為空集合）。之後每核准一張新圖，就在下表新增一列並附完整 prompt：

| App／設計稿 key | 檔案路徑 | 尺寸 | SHA-256 | 工具 | 生圖日期 | 參考圖 | Michael 核准 | 商用條款 |
|---|---|---|---|---|---|---|---|---|
| `fox-sit` | `design/art/papercut/fox-sit.jpg` | 1024×1024 | `80747ff50af9de18fddab091628095f9b266af25dba3d74f3555cae1d4aee81b` | Grok（個人帳號，模型名稱未記錄） | 2026-12-27 | 無 | 2026-12-27 Michael 傳來選定的圖 | 見 1.2 節，上架前要確認 |
| `bear-sit` | `design/art/papercut/bear-sit.jpg` | 1024×1024 | `df6e64c0e6498b59ce238b910d2b9371b95934f7d4308c7d74b0f5f0312d3886` | Grok（個人帳號，模型名稱未記錄） | 2026-12-27 | 無 | 2026-12-27 Michael 傳來選定的圖 | 見 1.2 節，上架前要確認 |
| `owl-sit` | `design/art/papercut/owl-sit.jpg` | 1024×1024 | `c12f71db9ea81dd9a4f87dd156e64e72475bdbf41c3de846426b96eb6ccfbf85` | Grok（個人帳號，模型名稱未記錄） | 2026-12-27 | 無 | 2026-12-27 Michael 傳來選定的圖 | 見 1.2 節，上架前要確認 |
| `fox-run` | `design/art/papercut/fox-run.png` | 1024×1024 | `446834694d0d948bc00d0b8d328218d3e7aa6f07756364ccc3b7f7f009cf9a0d` | Grok（個人帳號，模型名稱未記錄） | 2026-12-27 | `fox-sit.jpg` | 2026-12-27 Michael 傳來選定的圖 | 見 1.2 節，上架前要確認 |
| `bear-run` | `design/art/papercut/bear-run.png` | 1024×1024 | `59e0f7fc7a4d07d431ddcf3a0349a0a3043b410807b199300d4b311389e37446` | Grok（個人帳號，模型名稱未記錄） | 2026-12-27 | `bear-sit.jpg` | 2026-12-27 Michael 傳來選定的圖 | 見 1.2 節，上架前要確認 |
| `fox-cheer` | `design/art/papercut/fox-cheer.png` | 1024×1024 | `9df3ce299286442a159c00e3f29a92e13347790a3641b705b81571f978c683db` | Grok（個人帳號，模型名稱未記錄） | 2026-12-27 | `fox-sit.jpg` | 2026-12-27 Michael 傳來選定的圖 | 見 1.2 節，上架前要確認 |
| `bear-cheer` | `design/art/papercut/bear-cheer.png` | 1024×1024 | `502ea382c208ae418d82e89efc4a1d08db14e530f0be18ec7da5c7b799004795` | Grok（個人帳號，模型名稱未記錄） | 2026-12-27 | `bear-sit.jpg` | 2026-12-27 Michael 傳來選定的圖 | 見 1.2 節，上架前要確認 |
| `owl-cheer` | `design/art/papercut/owl-cheer.png` | 1024×1024 | `109a428044573a7dff2e4a67f93d7ce9d2b6af587376138e858bb44cb686966f` | Grok（個人帳號，模型名稱未記錄） | 2026-12-27 | `owl-sit.jpg` | 2026-12-27 Michael 傳來選定的圖 | 見 1.2 節，上架前要確認 |
| `sticker_bashi` | `design/art/papercut/stickers/sticker_bashi.jpg` | 1024×1024 | `add70b14ab0ab0e6c697dda12ae727278e9be3dbcf0dfa0701b531d9d55edca1` | Grok（個人帳號，模型名稱未記錄） | 2026-12-31 | `bear-sit.jpg` | 2026-12-31 Kaiyi 核准 | 見 1.2 節，上架前要確認 |
| `sticker_huayuan` | `design/art/papercut/stickers/sticker_huayuan.jpg` | 1024×1024 | `1bee991267e98ee5ed649f3f944eea755f0daf3051c6795b5411b391af57ee9c` | Grok（個人帳號，模型名稱未記錄） | 2026-12-31 | `fox-run.png` | 2026-12-31 Kaiyi 核准 | 見 1.2 節，上架前要確認 |
| `sticker_chedeng` | `design/art/papercut/stickers/sticker_chedeng.jpg` | 1024×1024 | `2597467daeae236e4028fa17dddf9e3ff656641dc2c51a163ca1d6a22da876c5` | Grok（個人帳號，模型名稱未記錄） | 2026-12-31 | `fox-run.png` | 2026-12-31 Kaiyi 核准 | 見 1.2 節，上架前要確認 |
| `sticker_laba` | `design/art/papercut/stickers/sticker_laba.jpg` | 1024×1024 | `4acc15514f801dbc7d3f01d173aef6f7e460af367fc418f59714909db2cb4e7b` | Grok（個人帳號，模型名稱未記錄） | 2026-12-31 | `fox-run.png` | 2026-12-31 Kaiyi 核准 | 見 1.2 節，上架前要確認 |
| `sticker_heshui` | `design/art/papercut/stickers/sticker_heshui.jpg` | 1024×1024 | `5cfc5f0c848836ed88f44f7bd15e763f5b4b798842a5f74e909baf23f320f745` | Grok（個人帳號，模型名稱未記錄） | 2026-12-31 | `bear-sit.jpg` | 2026-12-31 Kaiyi 核准 | 見 1.2 節，上架前要確認 |
| `sticker_shuidi` | `design/art/papercut/stickers/sticker_shuidi.jpg` | 1024×1024 | `76892eeb35e1e6ae1f35749111caab9d48298715b7184507ffe4ed83a4be92a6` | Grok（個人帳號，模型名稱未記錄） | 2026-12-31 | `fox-run.png` | 2026-12-31 Kaiyi 核准 | 見 1.2 節，上架前要確認 |
| `sticker_chufa` | `design/art/papercut/stickers/sticker_chufa.jpg` | 1024×1024 | `483401f41ec54085790103c92daeadc2dbc8c0bb9cd285dde2dffd5cf227e495` | Grok（個人帳號，模型名稱未記錄） | 2026-12-31 | `fox-run.png` | 2026-12-31 Kaiyi 核准 | 見 1.2 節，上架前要確認 |
| `sticker_mama` | `design/art/papercut/stickers/sticker_mama.jpg` | 1024×1024 | `d44c16954570e5311d3d98247cf09e14d02e7a70b50fc113d5171b9eb94d11e7` | Grok（個人帳號，模型名稱未記錄） | 2026-12-31 | `fox-sit.jpg` | 2026-12-31 Kaiyi 核准 | 見 1.2 節，上架前要確認 |
| `sticker_tiqiu` | `design/art/papercut/stickers/sticker_tiqiu.jpg` | 1024×1024 | `ae22c951cefba5bc2143df71374d247bafbb7916cb1932c59bae7fdabdad450d` | Grok（個人帳號，模型名稱未記錄） | 2026-12-31 | `bear-sit.jpg` | 2026-12-31 Kaiyi 核准 | 見 1.2 節，上架前要確認 |
| `sticker_gege` | `design/art/papercut/stickers/sticker_gege.jpg` | 1024×1024 | `0029a29ef35153b641d11dd19ae480d083ee42830f8b26005cd5fb060a523244` | Grok（個人帳號，模型名稱未記錄） | 2026-12-31 | `fox-sit.jpg` | 2026-12-31 Kaiyi 核准 | 見 1.2 節，上架前要確認 |
| `sticker_shubao` | `design/art/papercut/stickers/sticker_shubao.jpg` | 1024×1024 | `0e7188975b389ccce86f49215dcfb350301aaf70f0bfec6c6ec37543c41fe8b3` | Grok（個人帳號，模型名稱未記錄） | 2026-12-31 | `fox-run.png` | 2026-12-31 Kaiyi 核准 | 見 1.2 節，上架前要確認 |

---

## 4. 已取回素材之 SHA-256 與完整原始 Prompt

以下逐筆照錄原始生成紀錄，供日後比對與一致性參考。

### `style-a/map`

- 檔案：`design/art/style-a/map.png`
- SHA-256：`9ad899cfdcb59893eef4a0b344c9ef88ecad6179f2e5e3ae09faa5a07b07ebe0`
- 尺寸：1086×1448

```text
Use case: illustration-story.
Asset type: KidsAI style evaluation preview, not approved production art.
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
Primary request: A vertical treasure-map style island world seen from above, four small round islands connected by a winding path: a yellow island with a question-mark shaped hill and a box, a green island with a small bridge, an orange island with a little detective house, a purple island with a small stage with curtains. Clouds, gentle sea, lots of empty space at the bottom for buttons. Portrait 3:4.
```

### `style-a/characters`

- 檔案：`design/art/style-a/characters.png`
- SHA-256：`77fcbb5e3158b44abea0e20326fcd06570034f78467259a1c43b8a1f80a62f8b`
- 尺寸：1536×1024

```text
Use case: illustration-story.
Asset type: KidsAI style evaluation preview, not approved production art.
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
Primary request: Two characters side by side on a plain background: (1) "DianDian", a small round friendly robot buddy in coral color with a heart-shaped light on its chest, big kind eyes, short arms; (2) "Guess Hat", a talking magician's top hat in blue with a pointed tip, a friendly face on the hat band, and a small blank badge on the hat. The two must look clearly different in shape and color. Full body, front view. Do not place any writing on the blank badge.
```

### `style-a/card`

- 檔案：`design/art/style-a/card.png`
- SHA-256：`5bdef3bd2ca6d185f7b42a6186675b6a83542ab7b05cbbe9ee860674187e17c1`
- 尺寸：1254×1254

```text
Use case: illustration-story.
Asset type: KidsAI style evaluation preview, not approved production art.
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
Primary request: A single square card illustration of a sunny weather symbol: a smiling sun with a few small clouds, centered, plenty of margin, plain light background. Square 1:1. This is only a style evaluation sample, not the ambiguous-weather learning card in the final app.
```

### `d1/dian-turnaround`

- 檔案：`design/art/d1/dian-turnaround.png`
- SHA-256：`5f0388e98b31512e391df6cc7787f5fee0c4b32b434cdea147930e6814c3b9c8`
- 尺寸：1774×887

```text
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
Character turnaround sheet of "DianDian", a small round friendly robot buddy in coral color with a heart-shaped light on its chest, big kind eyes, short arms, same design as the reference image. Front view, side view, back view, consistent proportions, transparent background.
```

### `d1/dian-expressions`

- 檔案：`design/art/d1/dian-expressions.png`
- SHA-256：`20e1b49c8520522a99f88e86f9e516dc42d9b7d443e316f5e498ebd9cefe0f48`
- 尺寸：1536×1024

```text
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
Expression sheet of "DianDian" (same design as the reference image), four expressions: happy; curious (head slightly tilted, eyes wide); guiding (one arm reaching out and pointing to the side, as if showing the way); encouraging (both fists up, warm smile). Front view, transparent background.
```

---

## 5. 紙雕小動物的完整 Prompt

提供給 Grok 的提示詞如下。Grok 實際送出的內容若有改寫，取得後補登。

### `papercut/fox-sit`

```text
Layered paper-cut craft illustration of a single animal character, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, two or three stacked paper layers and small soft shadows between the layers. Clean, simple shapes with a bold clear silhouette that is still recognizable at 64 px. Front lighting, bright and gentle storybook colors, calm and friendly mood for children ages 3 to 8.
Character: a small friendly fox. Bright orange-red paper body (#E8552B), cream muzzle, chest and tail tip (#FFF3DC), dark brown inner ears and paws (#4A3328), a leaf-green neck scarf (#4F9A3A), round black eyes with one white highlight, closed-mouth gentle smile, fluffy tail visible on the left side. Pose: sitting upright, facing the viewer.
One character only, full body, centered, generous margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground, no scenery, no frame, and no shadow cast on it. No magenta anywhere on the character.
Original character design. No text, letters, numbers, Zhuyin or Chinese characters, no logos, no real people, no children, no existing cartoon characters, no sharp teeth, no claws, nothing scary. Square 1:1.
```

### `papercut/bear-sit`

```text
Layered paper-cut craft illustration of a single animal character, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, two or three stacked paper layers and small soft shadows between the layers. Clean, simple shapes with a bold clear silhouette that is still recognizable at 64 px. Front lighting, bright and gentle storybook colors, calm and friendly mood for children ages 3 to 8.
Character: a small round friendly bear. Warm brown paper body (#8A5A3B), lighter tan muzzle and paw pads (#D9A877), an open sunny-yellow vest (#F2B92E) with two small round buttons, round black eyes with one white highlight, closed-mouth gentle smile. Pose: sitting with legs forward, arms relaxed at the sides, facing the viewer.
One character only, full body, centered, generous margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground, no scenery, no frame, and no shadow cast on it. No magenta anywhere on the character.
Original character design. No text, letters, numbers, Zhuyin or Chinese characters, no logos, no real people, no children, no existing cartoon characters, no sharp teeth, no claws, nothing scary. Square 1:1.
```

### `papercut/owl-sit`

```text
Layered paper-cut craft illustration of a single animal character, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, two or three stacked paper layers and small soft shadows between the layers. Clean, simple shapes with a bold clear silhouette that is still recognizable at 64 px. Front lighting, bright and gentle storybook colors, calm and friendly mood for children ages 3 to 8.
Character: a small round friendly owl. Sky-blue paper body (#3F8FCB) with darker blue layered wing feathers (#2C6FA6), cream face discs and scalloped cream belly feathers (#FFF3DC), small orange beak and feet (#F08A3C), large round black eyes with one white highlight, two short soft ear tufts. Pose: standing upright with wings folded at the sides, facing the viewer.
One character only, full body, centered, generous margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground, no scenery, no frame, and no shadow cast on it. No magenta anywhere on the character.
Original character design. No text, letters, numbers, Zhuyin or Chinese characters, no logos, no real people, no children, no existing cartoon characters, no sharp teeth, no claws, nothing scary. Square 1:1.
```

### `papercut/fox-run`

```text
Layered paper-cut craft illustration of a single animal character, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, stacked paper layers and small soft shadows between the layers.
Use exactly the same character as in the attached reference image: same face, proportions, colors, clothing and paper texture. Only the pose changes.
Pose: running toward the right in side three-quarter view, happy open smile without teeth, holding one blank cream paper tile (#F3E3C3) out in front with both paws. The tile is completely blank, flat and fully visible.
One character only, full body, centered, generous margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground, no scenery, no frame, and no shadow cast on it. No magenta anywhere on the character.
No text, letters, numbers, Zhuyin or Chinese characters, no logos, no people, no sharp teeth, no claws, nothing scary. Square 1:1.
```

### `papercut/bear-run`

```text
Layered paper-cut craft illustration of a single animal character, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, stacked paper layers and small soft shadows between the layers.
Use exactly the same character as in the attached reference image: same face, proportions, colors, clothing and paper texture. Only the pose changes.
Pose: running toward the left in side three-quarter view, happy open smile without teeth, holding one blank cream paper tile (#F3E3C3) out in front with both paws. The tile is completely blank, flat and fully visible.
One character only, full body, centered, generous margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground, no scenery, no frame, and no shadow cast on it. No magenta anywhere on the character.
No text, letters, numbers, Zhuyin or Chinese characters, no logos, no people, no sharp teeth, no claws, nothing scary. Square 1:1.
```

### `papercut/fox-cheer`

```text
Layered paper-cut craft illustration of a single animal character, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, stacked paper layers and small soft shadows between the layers.
Use exactly the same character as in the attached reference image: same face, proportions, colors, clothing and paper texture. Only the pose changes.
Pose: standing and facing the viewer, both arms raised up in celebration, happy open smile without teeth.
One character only, full body, centered, generous margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground, no scenery, no frame, and no shadow cast on it. No magenta anywhere on the character.
No text, letters, numbers, Zhuyin or Chinese characters, no logos, no people, no sharp teeth, no claws, nothing scary. Square 1:1.
```

### `papercut/bear-cheer`

```text
Layered paper-cut craft illustration of a single animal character, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, stacked paper layers and small soft shadows between the layers.
Use exactly the same character as in the attached reference image: same face, proportions, colors, clothing and paper texture. Only the pose changes.
Pose: standing and facing the viewer, both arms raised up in celebration, happy open smile without teeth.
One character only, full body, centered, generous margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground, no scenery, no frame, and no shadow cast on it. No magenta anywhere on the character.
No text, letters, numbers, Zhuyin or Chinese characters, no logos, no people, no sharp teeth, no claws, nothing scary. Square 1:1.
```

### `papercut/owl-cheer`

```text
Layered paper-cut craft illustration of a single animal character, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, stacked paper layers and small soft shadows between the layers.
Use exactly the same character as in the attached reference image: same face, proportions, colors, clothing and paper texture. Only the pose changes.
Pose: standing and facing the viewer, both wings spread open and raised in celebration, happy open beak.
One character only, full body, centered, generous margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground, no scenery, no frame, and no shadow cast on it. No magenta anywhere on the character.
No text, letters, numbers, Zhuyin or Chinese characters, no logos, no people, no sharp teeth, no claws, nothing scary. Square 1:1.
```

---

## 6. 第一批紙雕貼紙的完整 Prompt

提供給 Grok 的提示詞如下，與 `batch1` 生圖規格原文相同。

### `papercut/stickers/sticker_bashi`

- 檔案：`design/art/papercut/stickers/sticker_bashi.jpg`
- SHA-256：`add70b14ab0ab0e6c697dda12ae727278e9be3dbcf0dfa0701b531d9d55edca1`
- 尺寸：1024×1024
- 出現位置：第 1 站 ㄅㄚ
- 參考圖：`design/art/papercut/bear-sit.jpg`
- 核准：2026-12-31 Kaiyi 核准
- 商用條款：見 1.2 節，上架前要確認

```text
Layered paper-cut collage illustration for a children's picture book, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, two or three stacked paper layers and small soft shadows between the layers. Use the attached paper-cut animal illustrations only as a reference for the paper texture, lighting and craft style. Clean, simple shapes with a bold clear silhouette that is still recognizable when small. Front lighting, bright, clear and cheerful storybook colors, calm and friendly mood for children ages 3 to 8.
```

### 共用構圖與背景

```text
A single self-contained composition, fully visible, centered, with generous empty margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground outside the subject, no surrounding scenery, no frame, and no shadow cast on it.
```

### 共用負面提示

有獨立負面提示欄位的工具可貼下面這段。Grok 等把限制寫在同一段的工具，直接使用下方每張圖的完整 prompt，裡面已包含相同限制。

```text
No text, letters, numbers, Zhuyin, Chinese characters, punctuation, musical notes, logos, labels, watermarks or speech bubbles. No real people, no human figures, no children, no existing cartoon characters, no brands. No magenta, pink-purple hues or magenta reflections on the subject. No background texture, no gradient, no cast shadow on the background, no frame, no white sticker outline, no cut-off parts. Nothing scary, no sharp teeth, no claws.
```

組合順序：共用風格前綴＋該張的 Subject＋共用構圖與背景＋負面提示＋`Square 1:1.`。下面每張都已附完整可直接使用的 prompt。

### 尺寸與去背

| 項目 | 規格 |
|---|---|
| 母檔 | 1024×1024，正方形；保留純 `#FF00FF` 背景 |
| 進 App | 透明 PNG，600×600 正方形畫布，單張通用（`idiom: universal`），和既有角色一樣不分 @2x、@3x |
| 去背 | 移除洋紅底與背景投影；保留物件本身紙層之間的陰影。去掉邊緣殘留的洋紅邊 |
| 縮放 | 依 alpha 範圍裁切，保持比例縮放；縮放時使用預乘透明度的 Lanczos。置中放在 600×600 透明畫布上，四邊至少留 8 px 透明邊 |
| 檢查 | 分別放在奶油色 `#FFF8EC` 和深色底上查看，確認沒有洋紅或灰黑髒邊；縮到 48 pt、72 pt 仍認得出 |
| 貼紙白邊 | 不畫進圖裡，由 SwiftUI 在需要時加上 |

小的內部空隙（例如書包提把內側、物件之間的縫隙）也要把洋紅去掉。

## 2. 逐張規格

### 1. 巴士（`sticker_bashi`）

- **出現位置：** 第 1 站 ㄅㄚ。詞 id：`w_bashi`。後續演出類型：`drive`。
- **檔名：** Asset key `sticker_bashi`；母檔 `design/art/papercut/stickers/sticker_bashi.png`（原始檔若是 JPG，保留原格式並相應改副檔名）；進 App 的檔案 `app/KidEducation/Assets.xcassets/sticker_bashi.imageset/sticker_bashi.png`。
- **畫面內容：** 一台圓角的藍色紙雕巴士，側面略帶一點前側，車頭朝右。車身主要為明亮的藍色，奶油色車頂，窗外緣用奶油色，車窗是淺藍色。兩個大的深灰棕色圓輪，輪心淺黃。車頂平坦寬闊，方便 PR 2 在上方疊放小熊。
- **構圖與尺寸：** 正方形 1:1，主體置中，四邊各留至少 10% 的洋紅背景。母檔 1024×1024；去背後轉成透明 PNG，放入 600×600 的正方形透明畫布。橫向車身完整入鏡，兩輪都看得到，車身長度約佔畫布寬度 75%，整體置中。
- **英文 prompt：**

```text
Layered paper-cut collage illustration for a children's picture book, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, two or three stacked paper layers and small soft shadows between the layers. Use the attached paper-cut animal illustrations only as a reference for the paper texture, lighting and craft style. Clean, simple shapes with a bold clear silhouette that is still recognizable when small. Front lighting, bright, clear and cheerful storybook colors, calm and friendly mood for children ages 3 to 8. Subject: A single friendly rounded paper-cut city bus in side view with a slight three-quarter front angle, facing right. Bright blue body, cream roof with a wide flat top, a row of large rounded light-blue windows, two big dark gray-brown wheels with pale yellow centers. Empty windows with no passengers and no driver. A single self-contained composition, fully visible, centered, with generous empty margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground outside the subject, no surrounding scenery, no frame, and no shadow cast on it. No text, letters, numbers, Zhuyin, Chinese characters, punctuation, musical notes, logos, labels, watermarks or speech bubbles. No real people, no human figures, no children, no existing cartoon characters, no brands. No magenta, pink-purple hues or magenta reflections on the subject. No background texture, no gradient, no cast shadow on the background, no frame, no white sticker outline, no cut-off parts. Nothing scary, no sharp teeth, no claws. Square 1:1.
```

### `papercut/stickers/sticker_huayuan`

- 檔案：`design/art/papercut/stickers/sticker_huayuan.jpg`
- SHA-256：`1bee991267e98ee5ed649f3f944eea755f0daf3051c6795b5411b391af57ee9c`
- 尺寸：1024×1024
- 出現位置：第 1 站 ㄏㄨㄚ
- 參考圖：`design/art/papercut/fox-run.png`
- 核准：2026-12-31 Kaiyi 核准
- 商用條款：見 1.2 節，上架前要確認

```text
Layered paper-cut collage illustration for a children's picture book, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, two or three stacked paper layers and small soft shadows between the layers. Use the attached paper-cut animal illustrations only as a reference for the paper texture, lighting and craft style. Clean, simple shapes with a bold clear silhouette that is still recognizable when small. Front lighting, bright, clear and cheerful storybook colors, calm and friendly mood for children ages 3 to 8. Subject: A single compact little garden on a small oval patch of fresh green grass. Three large distinct flowers: one coral-orange, one sunflower yellow and one sky blue, with green stems and leaves. Behind them stands a short, low fence of rounded cream-colored wooden pickets. The whole garden is one self-contained cutout. A single self-contained composition, fully visible, centered, with generous empty margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground outside the subject, no surrounding scenery, no frame, and no shadow cast on it. No text, letters, numbers, Zhuyin, Chinese characters, punctuation, musical notes, logos, labels, watermarks or speech bubbles. No real people, no human figures, no children, no existing cartoon characters, no brands. No magenta, pink-purple hues or magenta reflections on the subject. No background texture, no gradient, no cast shadow on the background, no frame, no white sticker outline, no cut-off parts. Nothing scary, no sharp teeth, no claws. Square 1:1.
```

### `papercut/stickers/sticker_chedeng`

- 檔案：`design/art/papercut/stickers/sticker_chedeng.jpg`
- SHA-256：`2597467daeae236e4028fa17dddf9e3ff656641dc2c51a163ca1d6a22da876c5`
- 尺寸：1024×1024
- 出現位置：第 1 站 ㄉㄥ
- 參考圖：`design/art/papercut/fox-run.png`
- 核准：2026-12-31 Kaiyi 核准
- 商用條款：見 1.2 節，上架前要確認

```text
Layered paper-cut collage illustration for a children's picture book, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, two or three stacked paper layers and small soft shadows between the layers. Use the attached paper-cut animal illustrations only as a reference for the paper texture, lighting and craft style. Clean, simple shapes with a bold clear silhouette that is still recognizable when small. Front lighting, bright, clear and cheerful storybook colors, calm and friendly mood for children ages 3 to 8. Subject: A single large round vintage car headlamp, front view angled slightly to the right. Thick light silver-gray outer ring, bright yellow circular lamp face with a lighter cream-yellow center, a short dark blue-gray mounting base underneath. Three short solid yellow paper rays extend to the right as a beam of light. A single self-contained composition, fully visible, centered, with generous empty margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground outside the subject, no surrounding scenery, no frame, and no shadow cast on it. No text, letters, numbers, Zhuyin, Chinese characters, punctuation, musical notes, logos, labels, watermarks or speech bubbles. No real people, no human figures, no children, no existing cartoon characters, no brands. No magenta, pink-purple hues or magenta reflections on the subject. No background texture, no gradient, no cast shadow on the background, no frame, no white sticker outline, no cut-off parts. Nothing scary, no sharp teeth, no claws. Square 1:1.
```

### `papercut/stickers/sticker_laba`

- 檔案：`design/art/papercut/stickers/sticker_laba.jpg`
- SHA-256：`4acc15514f801dbc7d3f01d173aef6f7e460af367fc418f59714909db2cb4e7b`
- 尺寸：1024×1024
- 出現位置：第 2 站 ㄅㄚ
- 參考圖：`design/art/papercut/fox-run.png`
- 核准：2026-12-31 Kaiyi 核准
- 商用條款：見 1.2 節，上架前要確認

```text
Layered paper-cut collage illustration for a children's picture book, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, two or three stacked paper layers and small soft shadows between the layers. Use the attached paper-cut animal illustrations only as a reference for the paper texture, lighting and craft style. Clean, simple shapes with a bold clear silhouette that is still recognizable when small. Front lighting, bright, clear and cheerful storybook colors, calm and friendly mood for children ages 3 to 8. Subject: A single cheerful golden toy trumpet in side view, facing right and tilted slightly upward. Wide flared bell on the right, short mouthpiece on the left, one simple curved loop of tubing in the middle, and three large round coral-colored valve buttons. Bright warm yellow-gold matte paper, not shiny metal. A single self-contained composition, fully visible, centered, with generous empty margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground outside the subject, no surrounding scenery, no frame, and no shadow cast on it. No text, letters, numbers, Zhuyin, Chinese characters, punctuation, musical notes, logos, labels, watermarks or speech bubbles. No real people, no human figures, no children, no existing cartoon characters, no brands. No magenta, pink-purple hues or magenta reflections on the subject. No background texture, no gradient, no cast shadow on the background, no frame, no white sticker outline, no cut-off parts. Nothing scary, no sharp teeth, no claws. Square 1:1.
```

### `papercut/stickers/sticker_heshui`

- 檔案：`design/art/papercut/stickers/sticker_heshui.jpg`
- SHA-256：`5cfc5f0c848836ed88f44f7bd15e763f5b4b798842a5f74e909baf23f320f745`
- 尺寸：1024×1024
- 出現位置：第 2 站 ㄏㄜ
- 參考圖：`design/art/papercut/bear-sit.jpg`
- 核准：2026-12-31 Kaiyi 核准
- 商用條款：見 1.2 節，上架前要確認

```text
Layered paper-cut collage illustration for a children's picture book, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, two or three stacked paper layers and small soft shadows between the layers. Use the attached paper-cut animal illustrations only as a reference for the paper texture, lighting and craft style. Clean, simple shapes with a bold clear silhouette that is still recognizable when small. Front lighting, bright, clear and cheerful storybook colors, calm and friendly mood for children ages 3 to 8. Subject: The same small round friendly brown bear as in the attached bear reference, with warm brown paper body (#8A5A3B), lighter tan muzzle (#D9A877) and an open sunny-yellow vest (#F2B92E). The bear is sitting upright in three-quarter view, holding a plain sky-blue cup to its mouth with both paws and drinking water. The cup is tilted slightly toward its mouth, and a small blue water surface is visible at the rim. The bear's eyes are content and its face is clearly visible. A single self-contained composition, fully visible, centered, with generous empty margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground outside the subject, no surrounding scenery, no frame, and no shadow cast on it. No text, letters, numbers, Zhuyin, Chinese characters, punctuation, musical notes, logos, labels, watermarks or speech bubbles. No real people, no human figures, no children, no existing cartoon characters, no brands. No magenta, pink-purple hues or magenta reflections on the subject. No background texture, no gradient, no cast shadow on the background, no frame, no white sticker outline, no cut-off parts. Nothing scary, no sharp teeth, no claws. Square 1:1.
```

### `papercut/stickers/sticker_shuidi`

- 檔案：`design/art/papercut/stickers/sticker_shuidi.jpg`
- SHA-256：`76892eeb35e1e6ae1f35749111caab9d48298715b7184507ffe4ed83a4be92a6`
- 尺寸：1024×1024
- 出現位置：第 2 站 ㄉㄧ
- 參考圖：`design/art/papercut/fox-run.png`
- 核准：2026-12-31 Kaiyi 核准
- 商用條款：見 1.2 節，上架前要確認

```text
Layered paper-cut collage illustration for a children's picture book, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, two or three stacked paper layers and small soft shadows between the layers. Use the attached paper-cut animal illustrations only as a reference for the paper texture, lighting and craft style. Clean, simple shapes with a bold clear silhouette that is still recognizable when small. Front lighting, bright, clear and cheerful storybook colors, calm and friendly mood for children ages 3 to 8. Subject: A single large water droplet standing upright, with a softly rounded pointed top and a wide rounded bottom. Outer layer of bright sky blue paper, inner layer of lighter blue paper, and one small cream-white curved highlight on the upper left. No face. A single self-contained composition, fully visible, centered, with generous empty margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground outside the subject, no surrounding scenery, no frame, and no shadow cast on it. No text, letters, numbers, Zhuyin, Chinese characters, punctuation, musical notes, logos, labels, watermarks or speech bubbles. No real people, no human figures, no children, no existing cartoon characters, no brands. No magenta, pink-purple hues or magenta reflections on the subject. No background texture, no gradient, no cast shadow on the background, no frame, no white sticker outline, no cut-off parts. Nothing scary, no sharp teeth, no claws. Square 1:1.
```

### `papercut/stickers/sticker_chufa`

- 檔案：`design/art/papercut/stickers/sticker_chufa.jpg`
- SHA-256：`483401f41ec54085790103c92daeadc2dbc8c0bb9cd285dde2dffd5cf227e495`
- 尺寸：1024×1024
- 出現位置：第 2 站 ㄔㄨ
- 參考圖：`design/art/papercut/fox-run.png`
- 核准：2026-12-31 Kaiyi 核准
- 商用條款：見 1.2 節，上架前要確認

```text
Layered paper-cut collage illustration for a children's picture book, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, two or three stacked paper layers and small soft shadows between the layers. Use the attached paper-cut animal illustrations only as a reference for the paper texture, lighting and craft style. Clean, simple shapes with a bold clear silhouette that is still recognizable when small. Front lighting, bright, clear and cheerful storybook colors, calm and friendly mood for children ages 3 to 8. Subject: The same small friendly fox as in the attached fox reference, with bright orange-red paper body (#E8552B), cream muzzle, chest and tail tip (#FFF3DC), dark brown inner ears and paws (#4A3328), and a leaf-green neck scarf (#4F9A3A). The fox wears a small plain brown backpack and strides cheerfully toward the right on a short cream path across a small oval green hill. One paw holds up a plain coral-orange triangular flag on a short wooden pole. Full body, tail visible. A single self-contained composition, fully visible, centered, with generous empty margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground outside the subject, no surrounding scenery, no frame, and no shadow cast on it. No text, letters, numbers, Zhuyin, Chinese characters, punctuation, musical notes, logos, labels, watermarks or speech bubbles. No real people, no human figures, no children, no existing cartoon characters, no brands. No magenta, pink-purple hues or magenta reflections on the subject. No background texture, no gradient, no cast shadow on the background, no frame, no white sticker outline, no cut-off parts. Nothing scary, no sharp teeth, no claws. Square 1:1.
```

### `papercut/stickers/sticker_mama`

- 檔案：`design/art/papercut/stickers/sticker_mama.jpg`
- SHA-256：`d44c16954570e5311d3d98247cf09e14d02e7a70b50fc113d5171b9eb94d11e7`
- 尺寸：1024×1024
- 出現位置：第 3 站 ㄇㄚ
- 參考圖：`design/art/papercut/fox-sit.jpg`
- 核准：2026-12-31 Kaiyi 核准
- 商用條款：見 1.2 節，上架前要確認

```text
Layered paper-cut collage illustration for a children's picture book, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, two or three stacked paper layers and small soft shadows between the layers. Use the attached paper-cut animal illustrations only as a reference for the paper texture, lighting and craft style. Clean, simple shapes with a bold clear silhouette that is still recognizable when small. Front lighting, bright, clear and cheerful storybook colors, calm and friendly mood for children ages 3 to 8. Subject: A warm mother fox and her baby fox as an animal family, in the same paper-cut style as the attached fox reference. The larger adult mother fox has bright orange-red paper (#E8552B), a cream muzzle and cream tail tip, and wears a plain sky-blue headscarf tied behind her head. She kneels gently with a loving closed-mouth smile, embracing a much smaller baby fox with a soft cream chest. The mother is about 1.6 times the height of the baby. Both animals are full body and clearly foxes. A single self-contained composition, fully visible, centered, with generous empty margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground outside the subject, no surrounding scenery, no frame, and no shadow cast on it. No text, letters, numbers, Zhuyin, Chinese characters, punctuation, musical notes, logos, labels, watermarks or speech bubbles. No real people, no human figures, no children, no existing cartoon characters, no brands. No magenta, pink-purple hues or magenta reflections on the subject. No background texture, no gradient, no cast shadow on the background, no frame, no white sticker outline, no cut-off parts. Nothing scary, no sharp teeth, no claws. Square 1:1.
```

### `papercut/stickers/sticker_tiqiu`

- 檔案：`design/art/papercut/stickers/sticker_tiqiu.jpg`
- SHA-256：`ae22c951cefba5bc2143df71374d247bafbb7916cb1932c59bae7fdabdad450d`
- 尺寸：1024×1024
- 出現位置：第 3 站 ㄊㄧ
- 參考圖：`design/art/papercut/bear-sit.jpg`
- 核准：2026-12-31 Kaiyi 核准
- 商用條款：見 1.2 節，上架前要確認

```text
Layered paper-cut collage illustration for a children's picture book, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, two or three stacked paper layers and small soft shadows between the layers. Use the attached paper-cut animal illustrations only as a reference for the paper texture, lighting and craft style. Clean, simple shapes with a bold clear silhouette that is still recognizable when small. Front lighting, bright, clear and cheerful storybook colors, calm and friendly mood for children ages 3 to 8. Subject: The same small round friendly brown bear as in the attached bear reference, with warm brown paper body (#8A5A3B), lighter tan muzzle (#D9A877) and an open sunny-yellow vest (#F2B92E). Side three-quarter view facing right: the bear balances on one foot and swings the other foot forward to kick a large round soccer ball just in front of it. The ball is cream-white with a few large dark navy blue patches. A small oval patch of green grass under the standing foot. A single self-contained composition, fully visible, centered, with generous empty margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground outside the subject, no surrounding scenery, no frame, and no shadow cast on it. No text, letters, numbers, Zhuyin, Chinese characters, punctuation, musical notes, logos, labels, watermarks or speech bubbles. No real people, no human figures, no children, no existing cartoon characters, no brands. No magenta, pink-purple hues or magenta reflections on the subject. No background texture, no gradient, no cast shadow on the background, no frame, no white sticker outline, no cut-off parts. Nothing scary, no sharp teeth, no claws. Square 1:1.
```

### `papercut/stickers/sticker_gege`

- 檔案：`design/art/papercut/stickers/sticker_gege.jpg`
- SHA-256：`0029a29ef35153b641d11dd19ae480d083ee42830f8b26005cd5fb060a523244`
- 尺寸：1024×1024
- 出現位置：第 3 站 ㄍㄜ
- 參考圖：`design/art/papercut/fox-sit.jpg`
- 核准：2026-12-31 Kaiyi 核准
- 商用條款：見 1.2 節，上架前要確認

```text
Layered paper-cut collage illustration for a children's picture book, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, two or three stacked paper layers and small soft shadows between the layers. Use the attached paper-cut animal illustrations only as a reference for the paper texture, lighting and craft style. Clean, simple shapes with a bold clear silhouette that is still recognizable when small. Front lighting, bright, clear and cheerful storybook colors, calm and friendly mood for children ages 3 to 8. Subject: An older brother fox kindly holding hands with his younger baby brother fox, as an animal family in the same paper-cut style as the attached fox reference. Both have bright orange-red paper bodies (#E8552B), cream muzzles and cream tail tips. The older brother is noticeably taller, wears a plain deep blue hoodie and a plain yellow baseball cap turned backward, and leans slightly toward the smaller fox. The younger fox holds the older brother's paw. Both face the viewer with friendly closed-mouth smiles, full body, tails visible. A single self-contained composition, fully visible, centered, with generous empty margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground outside the subject, no surrounding scenery, no frame, and no shadow cast on it. No text, letters, numbers, Zhuyin, Chinese characters, punctuation, musical notes, logos, labels, watermarks or speech bubbles. No real people, no human figures, no children, no existing cartoon characters, no brands. No magenta, pink-purple hues or magenta reflections on the subject. No background texture, no gradient, no cast shadow on the background, no frame, no white sticker outline, no cut-off parts. Nothing scary, no sharp teeth, no claws. Square 1:1.
```

### `papercut/stickers/sticker_shubao`

- 檔案：`design/art/papercut/stickers/sticker_shubao.jpg`
- SHA-256：`0e7188975b389ccce86f49215dcfb350301aaf70f0bfec6c6ec37543c41fe8b3`
- 尺寸：1024×1024
- 出現位置：第 3 站 ㄕㄨ；第 4 站共用
- 參考圖：`design/art/papercut/fox-run.png`
- 核准：2026-12-31 Kaiyi 核准
- 商用條款：見 1.2 節，上架前要確認

```text
Layered paper-cut collage illustration for a children's picture book, made from thick matte textured cardstock with visible paper grain, softly rounded cut edges, two or three stacked paper layers and small soft shadows between the layers. Use the attached paper-cut animal illustrations only as a reference for the paper texture, lighting and craft style. Clean, simple shapes with a bold clear silhouette that is still recognizable when small. Front lighting, bright, clear and cheerful storybook colors, calm and friendly mood for children ages 3 to 8. Subject: A single rounded school backpack seen from the front at a slight three-quarter angle. Bright grass-green main body, a large sunny-yellow front pocket with a simple short brown zipper pull, a rounded top handle, and a little of the dark green shoulder straps visible on both sides. Plain surfaces with no decorations. A single self-contained composition, fully visible, centered, with generous empty margin on all sides. Background: one completely flat, uniform, solid pure magenta (#FF00FF) filling the whole image, with no texture, no gradient, no ground outside the subject, no surrounding scenery, no frame, and no shadow cast on it. No text, letters, numbers, Zhuyin, Chinese characters, punctuation, musical notes, logos, labels, watermarks or speech bubbles. No real people, no human figures, no children, no existing cartoon characters, no brands. No magenta, pink-purple hues or magenta reflections on the subject. No background texture, no gradient, no cast shadow on the background, no frame, no white sticker outline, no cut-off parts. Nothing scary, no sharp teeth, no claws. Square 1:1.
```
