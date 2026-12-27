# 系統狀態

畫面不在使用中（`scenePhase != .active`）就蓋上中性遮罩（`KidEducationApp` 的 `PrivacyCover`：`Theme.bg` 的暖白底＋深綠 `character.book.closed.fill` 圖示，沒有任何文字或孩子的內容）。整個 App 的字級上限是 `accessibility2`（`KidEducationApp` 的 `.dynamicTypeSize(...DynamicTypeSize.accessibility2)`）。內容載不起來時整個 App 換成「內容載入失敗（請大人處理）」。減少動態效果在二階整局已於 2026-12-27 在 375×667 實看：合體直接顯示結果，沒有跑進來的動畫。一階的減少動態效果與 VoiceOver 仍需後續驗證。

## Sub-features

- `background-cover`：不在使用中時出現遮罩。
- `dynamic-type`：輔助使用字級下整階走得完。
- `content-load-error`：集數內容載不起來時顯示「內容載入失敗（請大人處理）」，不是空白或當掉。

## How to get to it (user POV)

- 打開 App 後切到背景，或下拉控制中心／叫出 App 切換器（`background-cover`）。
- 在「設定 → 輔助使用 → 顯示與文字大小」把字級調到最大，再玩一局（`dynamic-type`）。
- 安裝檔裡的 `content/` 壞掉或沒有任何可玩的站時，一打開 App 就看到（`content-load-error`）。

## Driving it with control-kideducation

- `background-cover`：needs-flow。`control-kideducation` 沒有把 App 切到背景的命令，`Flows.swift` 也還沒有背景流程（沒有任何 `XCUIDevice.press(.home)`），所以目前自動化到不了這個畫面（2026-12-27 再次確認）。
- `dynamic-type`：可證明。`control-kideducation sim text-size --size ax2`（accessibility-large）之後跑 `record --flow find-car-complete-hold-exit`、`merge-cars-complete-hold-exit` 與 `merge-cars-wrong-then-right`（卡片不會上下跳，只有大字級驗得到），錄完一定要 `sim text-size --size default` 改回來（doctor 的 text-size 會擋）。順序：**先在 default 字級跑 doctor**，改字級 → 錄 → 改回 default → 再做 `evidence frames`。
- `content-load-error`：verified-unreachable。要走到這個畫面得讓 App bundle 裡的 `content/` 載入失敗（缺少可玩的站或 JSON 壞掉），`control-kideducation` 沒有竄改已安裝 bundle 的命令，也沒有對應的啟動參數；在不改 `app/`／`content/` 的前提下自動化到不了（2026-12-27 確認）。

## Gotchas

- 遮罩的觸發條件比「進背景」寬：`.inactive` 也算，所以叫出 App 切換器、下拉控制中心、來電時都會立刻蓋上。看到非背景情境出現遮罩是正常的。
- 遮罩底色是 `Theme.bg` `#FFFDF7`（近白的暖白，不是明顯的米黃），圖示是 `Theme.action` 深綠；遮罩不再使用舊角色圖。
- 回到前景時會自動重念目前這一題：一階是 `GameStore.resume`、二階是 `MergeStore.resume` 重念音節；兩階的完成慶祝頁都不重念。
- 最大字級（ax2）在 375×667 上：一階改版前三張卡直排時，第三張會被切掉（2026-12-27 實測），所以注音題（`prompt == .symbol`）改成一律上二下一（兩張卡則並排一列）。舊的找車車題型仍是直排。改後三張卡不用捲動就完整可見（2026-12-27 在 375×667 實看，一般字級和 ax2 都是）。
- 完成頁的三隻動物在輔助使用字級下會縮小（高 100 變 64 pt），375×667 才不用捲動。
- 二階在輔助使用字級下會改排版：**作答中**題目區的大喇叭（`listen.play`）整個不顯示，車卡高度從 `Theme.optionCard`(140) 降到 96 pt、內距縮小（`MergeCarsView` 的 `typeSize.isAccessibilitySize` 分支）。要重聽只剩頂列的 `unit.replay`。完成頁則連 `unit.replay` 都沒有，見 [merge-cars](./merge-cars.md)。
- `snapshot` **一定停在冷啟動的地圖**：它只有 `--unit`／`--beat`，而這兩個啟動參數 App 已經讀了就丟，`SnapshotTree` 本身也不點任何東西。所以一階（連第 1 題）和二階的版面都量不到，要靠 `record --flow` 的縮時影格。
- 小螢幕（375×667）不能用這套工具鏈驗證：機型固定在 390×844（iPhone 17e／16e），`doctor` 的 `screen` 檢查硬性要求截圖 1170×2532，別的尺寸會 exit 3。要看小螢幕只能在工具鏈外手動開模擬器，而且**不能當作證據**。
