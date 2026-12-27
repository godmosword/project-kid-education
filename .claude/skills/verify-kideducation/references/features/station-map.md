# 冒險島地圖

打開 App 的第一個畫面。一條小路連著幾塊站牌，每站是 `content/episodes/index.json` 的一集。語音唸「選一站出發」。站牌寫站號和這站的四個注音，下面是兩個玩法的標記：耳朵是找注音、連結是合體，玩過就變黃底加 ✓。第一個沒玩完的站有綠色粗框和亮橘「玩這站」。全部站都能點，不上鎖。

目前三站：第 1 站 `ep_06`（ㄅㄏㄔㄉ）、第 2 站 `st_02`（ㄚㄜㄧㄨ；合體 ㄅㄚ、ㄏㄜ、ㄉㄧ、ㄔㄨ）、第 3 站 `st_03`（ㄇㄊㄍㄕ；合體 ㄇㄚ、ㄊㄧ、ㄍㄜ、ㄕㄨ）。

## Sub-features

- `open-station`：點站牌進入這站第一個還沒完成的玩法；兩個都完成就從找注音開始。
- `leave-station`：任何時候長按 X 回地圖；二階完成頁的主按鈕走到下一站，最後一站回地圖。
- `marks`：玩過的玩法變黃底加 ✓。
- `all-done`：全部玩完時掛彩旗，標題變「全部完成了」，沒有「玩這站」。

## How to get to it (user POV)

- 從主畫面打開 App。
- 在遊戲或完成頁長按左上 X 1.5 秒。

## Driving it with control-kideducation

- `record --flow find-car-launch`：冷啟動、看到地圖、點第 1 站。
- `record --flow merge-cars-next`：第 1 站二階完成頁按「下一站」，進入第 2 站。
- `record --flow station-two`：從地圖點第 2 站，打完找注音，再合起第一題。
- `record --flow station-last`：第 3 站合體 4 題，按「回地圖」，第 3 站的合體標記變黃，標題變「全部完成了」並掛彩旗。其他玩法先用 `-completeOthers` 標成完成。
- `record --flow find-car-complete-hold-exit`：長按 X 回地圖，再點同一站接到合體。

## Gotchas

- 冷啟動證明不要用 `-round`、`-openStage` 或 `-openEpisode`，它們會跳過地圖。`-resetProgress` 只清進度，仍停在地圖。
- 山丘、雲、燈塔是不會動的背景，捲動時留在原位。
- 最下面有一行「動物插圖：Created with Grok」，是條款要求的來源標示，不能點。
- 標記不是按鈕，整塊站牌才是。站牌裡的字是固定字級，大字級時只有標題變大。
- 站牌的無障礙標籤唸站號和完成狀態，不唸注音字形。
- 進背景時停止語音，回來不重唸。
- 要另外用 375×667 看站牌和「玩這站」有沒有被切掉。
