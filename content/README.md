# content

`content/` 底下的 JSON 是課程內容的唯一真實版本（single source of truth）。App 與 `pipeline/` 都以這裡為準，不在別處另存一份。

- `schema/` — JSON Schema（`common`、`zhuyin_symbols`、`zhuyin_level`、`episode`、`episode_index`）
- `zhuyin/` — 37 符號定義表（`symbols.json`），以及舊的 L1–L4 課程檔
- `episodes/` — 地圖上每一站的內容（一階 `find_car`、二階 `merge_cars`），順序照 `index.json`

## 驗證

```
python3 -m venv pipeline/.venv
pipeline/.venv/bin/pip install -r pipeline/requirements.txt
pipeline/.venv/bin/python pipeline/validate_content.py
pipeline/.venv/bin/python pipeline/validate_content.py --fixtures
```

改了 schema 或驗證規則，要跑 `pipeline/.venv/bin/python pipeline/fixtures/make_fixtures.py` 重新產生正反例，再跑 `--fixtures`。

## 課程結構

- `symbols.json`：21 聲母、3 介音、13 韻母、四聲與輕聲、結合韻。`tts_text` 是系統語音原型要念的字；`audio_key` 是之後預錄音檔的檔名（不含副檔名）。
- `level_1_symbols.json`～`level_4_mixed.json`：舊的分級課程。App 已經不讀這四個檔，對應的畫面也移除了；檔案、schema 和驗證規則等另案處理。

- `ep-06.json` 的一階題型：`symbol` 是聽音找注音（`target`、`options` 填注音符號 id）；`word`、`initial` 是找車車（`target` 填詞、`options` 填角色）。目前每一站都是 `symbol`。
- 新增一站：加一個內容檔，並把 `episode_id` 加進 `index.json`，App 的地圖就會多一塊站牌。只用 `symbol` 題型時不必填 `source_slug`、`cover_image`、`characters` 和詞的 `image`。
- 目前十站，檔名是 `ep-06.json` 和 `st-02.json` 到 `st-10.json`，37 個注音都找得到。每站的注音和合體列在 [station-map.md](../.claude/skills/verify-kideducation/references/features/station-map.md)。
- 選項位置：第一張是狐狸、第二張是小熊、第三張是貓頭鷹，名字的開頭音要和卡片一致，才不會誤導。所以 ㄏ 放第一張、ㄒ 放第二張，三張卡時 ㄇ 放第三張。
- 第 4 站起，容易聽混的注音不放在同一題，例如 ㄓㄗ、ㄔㄘ、ㄕㄙ、ㄣㄥ、ㄢㄤ、ㄈㄏ、ㄋㄌ。

## 規則代號

| 代號 | 意思 |
|---|---|
| R-JSON | 不是合法 JSON |
| R-DUP-KEY | 同一物件裡有重複的鍵 |
| R-KIND | `kind` 不是 `zhuyin_symbols` 或 `zhuyin_level` |
| R-CLOSED | 出現沒有定義的欄位 |
| R-REQUIRED | 缺少必填欄位 |
| R-LEN、R-COUNT、R-ENUM、R-PATTERN、R-TYPE、R-RANGE、R-SHAPE | schema 值域或結構不符 |
| R-NFC | 字串沒有做 NFC 正規化 |
| R-STRING-LEAK | 字串含網址、網域、data URI、email、電話，或文字裡有半形 `:`、`@` |
| R-BANNED-WORD | 含禁用詞 |
| R-DUP-ID | id 重複 |
| R-SYMBOLS | 37 符號不完整或聲介韻數量不符 |
| R-TONES | 聲調不是 1–4 與輕聲 |
| R-AUDIO-KEY | 音檔 key 格式不對 |
| R-TTS | 缺少系統語音要念的文字 |
| R-REF | 引用了不存在的符號、聲調、結合韻或答案 |
| R-SPELL | 拼讀拆解或順序不合法 |
| R-UNLOCK | 解鎖前置不存在或等級不對 |
| R-LEVEL-ORDER | 不是剛好 L1–L4 且順序正確 |
| R-EP-REF | 車車小遊戲引用了不存在的角色、詞、符號或集數 |
| R-EP-OPTIONS | 一階選項不是 2–3 個、有重複，或正解不在選項裡 |
| R-EP-INITIAL | 開頭音題的干擾車和正解開頭音相同 |
| R-EP-TTS | 詞或音節的 `tts_text` 缺少，或只是注音字形 |
| R-EP-SPELL | 音節的 `parts` 和 `zhuyin` 不一致，或二階兩台車合起來不等於音節 |
| R-EP-MERGE | 二階車的種類不對（左聲母、右韻母），或干擾車數量不對、和正解相同（第 1 題 0 台，之後每題 1 台） |
| R-EP-ORDER | 第 2 站起，合體用到了還沒教過的注音 |
| R-EP-IMAGE | 圖 key 不是 `car_*` 或 `prop_*` |
| R-EP-SUMMON | 合體例詞的 id 不能推導成貼紙名，或跨站的詞與貼紙不是一一對應 |
| R-EP-SUMMON-ASSET | 已登錄的貼紙與 Asset Catalog 內的 `sticker_*` 圖不一致 |
