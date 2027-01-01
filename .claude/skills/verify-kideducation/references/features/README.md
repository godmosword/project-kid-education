# ㄅㄆㄇ冒險島驗證地圖

這個資料夾是驗證 App 使用者看得到的行為時的維護來源。操作 App 前先讀這份索引，再用對應的功能檔當作步驟。

文中的 `control-kideducation` 指 `.claude/skills/verify-kideducation/control-kideducation`，一律在 repo 根目錄執行。

## Baseline preconditions

- 專用模擬器 `KidEducation-Verify` 已開機，status bar 已覆寫（每日維護是 `KidEducation-Maintain`）。
- 已用 `control-kideducation build && control-kideducation install` 裝上**目前原始碼**的 Debug build。
- `control-kideducation doctor` 回傳 `"ok": true`。
- 每次冷啟動都停在冒險島地圖。

## Driving conventions

- 流程測試用 `accessibilityIdentifier` 找元素：

| identifier | 元素 | 何時存在 |
|---|---|---|
| `stationmap.home` | 地圖最外層容器 | 在地圖上 |
| `stationmap.title` | 「選一站出發」；全部玩完是「全部完成了」 | 在地圖上 |
| `station.<集數 id>` | 站牌，例如 `station.ep_06`、`station.st_02` | 在地圖上 |
| `parent.open` | 地圖右上角「給大人」 | 在地圖上（跟著內容捲動） |
| `stickerbook.open` | 地圖上方、「給大人」左邊的貼紙簿按鈕 | 在地圖上（跟著內容捲動） |
| `stickerbook.home`、`stickerbook.camp`、`stickerbook.tray`、`stickerbook.close` | 貼紙簿容器、營地、收納列、點一下離開 | 在貼紙簿 |
| `stickerbook.empty` | 「玩合體，拿貼紙」 | 貼紙簿裡一張貼紙都沒有時 |
| `sticker.tray.<id>`、`sticker.placed.<id>` | 收納列或營地上的貼紙，例如 `sticker.tray.sticker_bashi` | 已收集的貼紙；未收集的不出現 |
| `parent.home`、`parent.close`、`parent.privacy` | 說明頁容器、「回地圖」、隱私權政策區塊 | 在說明頁 |
| `game.classroom` | 一階畫面最外層容器 | 一階遊戲中與一階完成頁 |
| `merge.classroom` | 二階畫面最外層容器 | 二階遊戲中與二階完成頁 |
| `findcar.home` | 找注音畫面容器 | 一階作答中 |
| `findcar.prompt` | 題目文字「聽一聽，找注音」（沒有中文語音時是「找出ㄅ」） | 一階作答中、還沒有回饋時；有回饋時換成 `feedback` |
| `listen.play` | 再聽一次（題目區大喇叭） | 一階作答中；二階作答中也有，但沒有中文語音時或輔助使用字級下不顯示（改用頂列的 `unit.replay`） |
| `option.<id>` | 注音卡，例如 `option.sym_b` | 一階作答中；語音還在唸時是 disabled，唸完才能點 |
| `feedback` | 回饋文字（答對了！／再試一次／先點左邊這張／碰！；二階沒有中文語音時，點錯是「再試一次，找ㄜ」） | 作答之後。兩階都是**題目文字本身換成回饋**，所以同一個元素的 identifier 會從 `findcar.prompt`／`merge.prompt` 變成 `feedback` |
| `unit.replay` | 頂列再念一次 | 遊戲中（兩階共用頂列）；完成頁不出現 |
| `unit.next` | 下一個／完成 | 該題答對（或合體）後 |
| `game.toMerge` | 玩合體 | 一階第 1 題點卡片之前（喇叭旁），以及一階完成頁 |
| `merge.home` | 二階作答區容器 | 二階作答中（合體後仍在） |
| `merge.prompt` | 二階題目文字「聽一聽，把注音合起來」（沒有中文語音時是「把ㄅ和ㄚ合起來」，無障礙標籤用發音字「把玻和阿合起來」） | 二階作答中、**還沒有回饋時**；有回饋時這個 identifier 會換成 `feedback` |
| `voice.hint` | 請大人安裝中文（台灣）語音的提示 | 沒有中文語音時：一階作答中、二階合體之前 |
| `merge.initial.<符號 id>`、`merge.final.<符號 id>` | 左邊的注音、右邊的注音（干擾也用後者） | 二階合體之前 |
| `merge.result` | 合體後的車＋注音（部分題目另加詞） | 二階該題合體後 |
| `merge.summon` | 合體成功後冒出的紙雕貼紙 | 第 1–3 站有例詞且圖已入庫的題目合體後 |
| `merge.next`、`merge.playAgain` | 下一站（最後一站是「回地圖」）、再玩合體 | 二階完成頁 |
| `game.playAgain` | 完成頁再玩一次 | 一階完成頁 |
| `lesson.celebrate` | 完成慶祝頁 | 一局完成後（兩階共用） |
| `lesson.stars` | 完成頁星星列 | 一局完成後 |
| `unit.exit` | 頂列的 X（長按離開） | 遊戲中與完成頁 |

- 頂列的進度點沒有 identifier，只有無障礙標籤（例如「第 1 關，共 4 關」）；完成頁也還在頂列，不要拿它當「完成頁沒有點點」的反證。
- 冷啟動證明不要用 `-round` 或 `-openStage`。`Flow.launch(episode:stage:round:completeOthers:)` 只能準備前置狀態。

## Full sweep

| 功能 | 進入點 | 怎麼證明 |
|---|---|---|
| [station-map](./station-map.md) | `open-station`：打開 App → 地圖 → 點第 1 站 | 可證明：`record --flow find-car-launch` |
| station-map | `next-station`：第 1 站二階完成頁 → 下一站 → 第 2 站 | 可證明：`record --flow merge-cars-next` |
| station-map | `station-two`：地圖 → 第 2 站找注音 4 題 → 合體 | 可證明：`record --flow station-two` |
| station-map | `station-four`：地圖往下捲 → 第 4 站找注音 4 題 → 合體 | 可證明：`record --flow station-four` |
| station-map | `resume`：第 9 站長按 X → 地圖自動停在第 9 站 → 接回合體 | 可證明：`record --flow station-resume` |
| station-map | `next-station`：第 9 站二階完成頁 → 下一站 → 第 10 站 | 可證明：`record --flow station-nine-next` |
| station-map | `leave-station`、`all-done`：最後一站合體 4 題 → 回地圖，全部完成 | 可證明：`record --flow station-last` |
| [parent-guide](./parent-guide.md) | `open-close`：地圖 → 給大人 → 捲到隱私權政策 → 回地圖 | 可證明：`record --flow parent-guide`（還沒在 Mac 上跑過） |
| [find-car](./find-car.md) | `cold-launch`：從主畫面打開 App → 地圖 → 找注音 | 可證明：`record --flow find-car-launch` |
| find-car | `wrong-then-right`：點錯再點對 | 可證明：`record --flow find-car-wrong-then-right` |
| find-car | `play-again`：完成頁按再玩一次 → 第 1 題 | 可證明：`record --flow find-car-play-again` |
| [progress](./progress.md) | 完成頁長按離開 → 地圖 → 同一站接到合體 | 可證明：`record --flow find-car-complete-hold-exit` |
| [merge-cars](./merge-cars.md) | `from-find-car`：冷啟動 → 地圖 → 第 1 站 → 玩合體 → 合起第一題 | 可證明：`record --flow merge-cars-from-find-car` |
| merge-cars | `wrong-then-right`：順序點反 → 點干擾車 → 點對 | 可證明：`record --flow merge-cars-wrong-then-right` |
| merge-cars | `no-voice`：沒有中文語音 → 玩合體 → 寫出題目 → 點錯 → 點對 | 可證明：`record --flow merge-cars-no-voice` |
| merge-cars、progress | `complete-hold-exit`：打完二階、完成頁長按離開 | 可證明：`record --flow merge-cars-complete-hold-exit` |
| [summon](./summon.md) | `merge-summon`：第 1 站合體成功 → 貼紙冒出 → 下一個 | 可證明：`record --flow merge-summon` |
| summon | `che-no-summon`：第 1 站ㄔㄜ合體後沒有貼紙 | 可證明：`record --flow merge-summon-che` |
| summon | `reduce-motion`：減少動態效果時仍看得到貼紙 | 可證明：`record --flow merge-summon-reduce-motion` |
| [sticker-book](./sticker-book.md) | `empty`：地圖 → 貼紙簿 → 看到溫和引導 → 回地圖 | 可證明：`record --flow sticker-book-empty` |
| sticker-book | `place`：貼紙簿 → 點選放置 → 拖曳 → 返回 → 再開仍在 | 可證明：`record --flow sticker-book-place` |
| sticker-book | `move`：拖曳放到營地，再拖回收納列 | 可證明：`record --flow sticker-book-move` |
| sticker-book | `relaunch`：擺好後關掉 App 再開，貼紙仍在 | 可證明：`record --flow sticker-book-relaunch` |
| sticker-book | `tray`：11 張貼紙，橫滑收納列到最後一張 → 往上拖進營地 → 再點選放一張 | 可證明：`record --flow sticker-book-tray` |
| [system-states](./system-states.md) | `dynamic-type`：輔助使用字級下打完整階 | 可證明：`sim text-size --size ax2` 後跑 `record --flow find-car-complete-hold-exit`／`merge-cars-complete-hold-exit`，錄完改回 `--size default` |
| system-states | `background-cover`：進背景遮罩 | needs-flow |

## Features

- [冒險島地圖](./station-map.md)：選站、完成標記、離開一站。
- [給大人](./parent-guide.md)：家長說明與隱私權政策。
- [聽聲音找注音](./find-car.md)：聽題、點卡、完成頁。
- [兩台車車合體](./merge-cars.md)：聽音節、先點聲母車再點韻母車、合體、完成頁。
- [合體召喚貼紙](./summon.md)：第 1–3 站合體成功後冒出紙雕貼紙並收集。
- [貼紙簿](./sticker-book.md)：探險營地、擺放與收回。
- [進度](./progress.md)：本機保存。
- [系統狀態](./system-states.md)：進背景遮罩、輔助使用字級。
