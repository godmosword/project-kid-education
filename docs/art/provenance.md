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
- **標示來源**：條款要求依[品牌準則](https://spacexsi.com/legal/brand-guidelines)標示。做法是在地圖最下面和 App Store 說明寫「動物插圖：Created with Grok」，不使用商標圖，也不做連結。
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
