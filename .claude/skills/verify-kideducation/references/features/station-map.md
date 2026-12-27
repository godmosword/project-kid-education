# 冒險島地圖

打開 App 的第一個畫面。一條小路連著幾塊站牌，每站是 `content/episodes/index.json` 的一集。語音唸出畫面標題：還有沒玩完的站時是「選一站出發」，全部玩完時唸的是「全部完成了」。站牌寫站號和這站的四個注音，下面是兩個玩法的標記：耳朵是找注音、連結是合體，玩過就變黃底加 ✓。第一個沒玩完的站有綠色粗框和亮橘「玩這站」。全部站都能點，不上鎖。

目前三站：第 1 站 `ep_06`（ㄅㄏㄔㄉ）、第 2 站 `st_02`（ㄚㄜㄧㄨ；合體 ㄅㄚ、ㄏㄜ、ㄉㄧ、ㄔㄨ）、第 3 站 `st_03`（ㄇㄊㄍㄕ；合體 ㄇㄚ、ㄊㄧ、ㄍㄜ、ㄕㄨ）。

## Sub-features

- `open-station`：點站牌進入這站第一個還沒完成的玩法；兩個都完成就從找注音開始。
- `next-station`：二階完成頁的主按鈕「下一站」直接帶到下一站，不經過地圖。
- `leave-station`：任何時候長按 X 回地圖；最後一站的二階完成頁主按鈕是「回地圖」。
- `marks`：玩過的玩法變黃底加 ✓。
- `all-done`：全部玩完時掛彩旗，標題變「全部完成了」，沒有「玩這站」。

## How to get to it (user POV)

- 從主畫面打開 App。
- 在遊戲或完成頁長按左上 X 1.5 秒。

## Driving it with control-kideducation

- `record --flow find-car-launch`：冷啟動、看到地圖、點第 1 站。
- `record --flow merge-cars-next`：第 1 站二階完成頁按「下一站」，進入第 2 站。
- `record --flow station-two`：從地圖點第 2 站，打完找注音，再合起第一題。
- `record --flow station-last`：第 3 站合體 4 題，按「回地圖」，標題變「全部完成了」。其他玩法先用 `-completeOthers` 標成完成。流程本身只斷言 `stationmap.title` 和 `station.st_03` 的無障礙標籤；**彩旗和黃底 ✓ 標記只能從影格／截圖看**（彩旗是 `accessibilityHidden`）。
- `record --flow find-car-complete-hold-exit`：長按 X 回地圖，再點同一站接到合體。

## Gotchas

- 冷啟動證明不要用 `-round`、`-openStage` 或 `-openEpisode`，它們會跳過地圖。`-resetProgress` 只清進度，仍停在地圖。
- 地圖一出現會自動把第一個沒玩完的站捲到畫面中央。三站在預設字級通常放得下所以看不出來；大字級或小螢幕會明顯，判圖時別把它當成捲動位置不對。
- 山丘、雲、燈塔是不會動的背景，捲動時留在原位。
- 站牌上的四個注音來自這站找注音題目的答案（`find_car.rounds` 的 target），不是集數檔裡的獨立欄位；集數的 `title`（例如 ep_06 的「安安救護車」）在地圖上不顯示。
- 最下面有一行「動物插圖：Created with Grok」，是條款要求的來源標示，不能點；identifier 是 `stationmap.credit`。
- 標記不是按鈕，整塊站牌才是。站牌裡的字是固定字級，大字級時只有標題變大。
- 站牌的無障礙標籤唸站號和完成狀態，不唸注音字形；**目前這一站另外有 value「玩這站」**，要用程式分辨哪一站是目前站就讀 value，不是 label。
- 進背景時停止語音，回來不重唸。
- 想看小螢幕（375×667）站牌和「玩這站」有沒有被切掉，只能在這套工具鏈之外手動開模擬器：`doctor` 的 `screen` 檢查要求 1170×2532，別台會 exit 3，小螢幕畫面不能當證據（見 [system-states](./system-states.md)）。
