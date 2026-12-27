# 聽聲音找注音

冷啟動 App 直接進入 ep-6 的一階。系統語音唸一個注音的音，畫面放 2–3 張超大注音卡，孩子點出聽到的那一個。共 4 題：ㄅ、ㄏ、ㄔ、ㄉ，也就是二階四題的聲母。點錯顯示「再試一次」、重唸題目，正確的卡加粗框和手指並輕晃；點對顯示「答對了！」並可前進。打完 4 題到完成頁，依答錯次數給星星。按「再玩一次」或長按 X 會從第 1 題重新開始，並自動唸題目。第 1 題點卡片之前，喇叭旁有「玩合體」可以直接進二階；完成頁也有，見 [merge-cars](./merge-cars.md)。完成頁一出現就寫入本機進度。

feature id 與進度代號仍是 `find-car`、`ep_06.find_car`，原本的星星才會留著。

## Sub-features

- `cold-launch`：打開 App 就看到找注音，沒有地圖。
- `wrong-then-right`：點錯可重試，點對出現下一步。
- `play-again`：完成頁按「再玩一次」回到第 1 題。
- `complete-hold-exit`：完成頁長按 X 離開後回到找注音，進度已寫入。

## How to get to it (user POV)

- 從主畫面打開 App。

## Driving it with control-kideducation

- `record --flow find-car-launch`：冷啟動看到找注音。
- `record --flow find-car-wrong-then-right`：點錯再點對。
- `record --flow find-car-complete-hold-exit`：打完 4 題、完成頁長按離開。
- `record --flow find-car-play-again`：完成頁按「再玩一次」，回到第 1 題。

## Gotchas

- 啟動參數只能準備前置狀態。冷啟動證明不要用 `-round`。
- 題目文字不寫出答案。只有手機沒有中文（台灣）語音時才顯示「找出ㄅ」和安裝語音的提示；模擬器可能沒有這個語音，看到這個畫面不是錯誤。
- 模擬器證明不了發音。重新開始後會自動唸第一題，由單元測試 `GameRestartTests` 證明。
- 有ㄏ的題目，ㄏ一定在第一張：這個位置之後會放狐狸，「狐」是ㄏ開頭。
- 三張卡是上面兩張、下面一張；輔助使用字級改直排。回饋會換掉題目文字，不另外佔位置。
- 注音卡目前沒有動物圖，等素材核准。
- 文字應是圓體（粉圓）。看到方正的系統字，代表字型沒載入。
- 舊的找車車題型（`word`、`initial`）程式仍支援，但目前內容沒有用到。
