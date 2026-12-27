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
| `stationmap.credit` | 最下面的「動物插圖：Created with Grok」 | 在地圖上（不是按鈕） |
| `game.classroom` | 一階畫面最外層容器 | 一階遊戲中與一階完成頁 |
| `merge.classroom` | 二階畫面最外層容器 | 二階遊戲中與二階完成頁 |
| `findcar.home` | 找注音畫面容器 | 一階作答中 |
| `findcar.prompt` | 題目文字「聽一聽，找注音」（沒有中文語音時是「找出ㄅ」） | 一階作答中、還沒有回饋時；有回饋時換成 `feedback` |
| `listen.play` | 再聽一次（題目區大喇叭） | 一階作答中；二階作答中也有，但輔助使用字級下不顯示（改用頂列的 `unit.replay`） |
| `option.<id>` | 注音卡，例如 `option.sym_b` | 一階作答中 |
| `feedback` | 回饋文字（答對了！／再試一次／先點左邊這張／碰！） | 作答之後。兩階都是**題目文字本身換成回饋**，所以同一個元素的 identifier 會從 `findcar.prompt`／`merge.prompt` 變成 `feedback` |
| `unit.replay` | 頂列再念一次 | 遊戲中（兩階共用頂列）；**完成頁不出現**（兩階都是） |
| `unit.next` | 下一個／完成 | 該題答對（或合體）後 |
| `game.toMerge` | 玩合體 | 一階第 1 題點卡片之前（喇叭旁），以及一階完成頁 |
| `merge.home` | 二階作答區容器 | 二階作答中（合體後仍在） |
| `merge.prompt` | 二階題目文字「聽一聽，把注音合起來」 | 二階作答中、**還沒有回饋時**；有回饋時這個 identifier 會換成 `feedback` |
| `merge.initial.<id>`、`merge.final.<id>` | 左邊的注音、右邊的注音（干擾也用後者）。`<id>` 是符號或**複韻母** id，例如 ep_06 第 3 題右邊是 `merge.final.cmp_ua`（ㄨㄚ） | 二階合體之前 |
| `merge.result` | 合體後的狐狸和小熊＋大字注音（部分題目另加詞） | 二階該題合體後 |
| `merge.next`、`merge.playAgain` | 下一站（最後一站是「回地圖」）、再玩合體 | 二階完成頁 |
| `game.playAgain` | 完成頁再玩一次 | 一階完成頁 |
| `lesson.celebrate` | 完成慶祝頁 | 一局完成後（兩階共用） |
| `lesson.stars` | 完成頁星星列 | 一局完成後 |
| `unit.exit` | 頂列的 X（長按離開） | 遊戲中與完成頁 |

- 頂列的進度點沒有 identifier，只有無障礙標籤（例如「第 1 關，共 4 關」）；完成頁也還在頂列，不要拿它當「完成頁沒有點點」的反證。
- 完成頁的按鈕出現 0.8 秒內點不會有反應（兩階都是）；太早點會看起來像沒反應。
- 冷啟動證明不要用 `-round` 或 `-openStage`。`Flow.launch(episode:stage:round:completeOthers:)` 只能準備前置狀態。
- 彩旗、紙雕小動物、卡片黃底等視覺只能從影格／截圖驗，無障礙樹上看不到。

## Full sweep

| 功能 | 進入點 | 怎麼證明 |
|---|---|---|
| [station-map](./station-map.md) | `open-station`：打開 App → 地圖 → 點第 1 站 | 可證明：`record --flow find-car-launch` |
| station-map | `next-station`：第 1 站二階完成頁 → 下一站 → 第 2 站 | 可證明：`record --flow merge-cars-next` |
| station-map | `station-two`：地圖 → 第 2 站找注音 4 題 → 合體 | 可證明：`record --flow station-two` |
| station-map | `leave-station`、`all-done`、`marks`：最後一站合體 4 題 → 回地圖，全部完成 | 可證明：`record --flow station-last`（彩旗與黃底 ✓ 看影格，不是流程斷言） |
| [find-car](./find-car.md) | `cold-launch`：從主畫面打開 App → 地圖 → 找注音 | 可證明：`record --flow find-car-launch` |
| find-car | `wrong-then-right`：點錯再點對 | 可證明：`record --flow find-car-wrong-then-right` |
| find-car | `play-again`：完成頁按再玩一次 → 第 1 題 | 可證明：`record --flow find-car-play-again` |
| [progress](./progress.md) | 完成頁長按離開 → 地圖 → 同一站接到合體 | 可證明：`record --flow find-car-complete-hold-exit` |
| [merge-cars](./merge-cars.md) | `from-find-car`：冷啟動 → 地圖 → 第 1 站 → 玩合體 → 合起第一題 | 可證明：`record --flow merge-cars-from-find-car` |
| merge-cars | `wrong-then-right`：順序點反 → 點干擾卡 → 點對 | 可證明：`record --flow merge-cars-wrong-then-right` |
| merge-cars、progress | `complete-hold-exit`：打完二階、完成頁長按離開回地圖 | 可證明：`record --flow merge-cars-complete-hold-exit` |
| [system-states](./system-states.md) | `dynamic-type`：輔助使用字級下打完整階 | 可證明：`sim text-size --size ax2` 後跑 `record --flow find-car-complete-hold-exit`／`merge-cars-complete-hold-exit`，錄完改回 `--size default` |
| system-states | `background-cover`：不在使用中時的遮罩 | needs-flow（CLI 沒有切背景的命令，`Flows.swift` 也還沒有這支流程） |
| system-states | `content-load-error`：內容載入失敗頁 | verified-unreachable（前提：要讓已安裝 bundle 的 `content/` 載入失敗；CLI 沒有竄改 bundle 的命令，也沒有對應啟動參數） |
| [map](./map.md)、[zhuyin-map](./zhuyin-map.md)、[unit-flow](./unit-flow.md)、[listen-pick](./listen-pick.md)、[tone](./tone.md)、[spell-drag](./spell-drag.md)、[choice-question](./choice-question.md)、[drag](./drag.md)、[review-and-sticker](./review-and-sticker.md)、[observer-menu](./observer-menu.md) | 舊 L1–L4 入口 | verified-unreachable（前提：`RootView` 只建立 `StationMapView`／`GameView`／`MergeCarsView`，`UnitView`／`LessonView`／`MapView` 全無建構點，所以沒有任何使用者路徑走得到；程式與內容仍在，待清理 PR 刪除） |

## Features

- [冒險島地圖](./station-map.md)：選站、完成標記、下一站、離開一站。
- [聽聲音找注音](./find-car.md)：聽題、點卡、完成頁。
- [兩台車車合體](./merge-cars.md)：聽音節、先點左邊的聲母再點右邊的韻母、合體、完成頁。
- [進度](./progress.md)：本機保存。
- [系統狀態](./system-states.md)：不在使用中的遮罩、輔助使用字級、內容載入失敗頁。
- 舊地圖與 L1–L4 功能檔暫留，待之後清理 PR 刪除。
