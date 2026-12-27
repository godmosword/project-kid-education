# 本機進度

完成一局找注音或車車合體會給星星與完成頁。兩階分開記（`ep_06.find_car`、`ep_06.merge_cars`）。看到完成頁時就寫入進度。進度只存在這台裝置的 UserDefaults（鍵 `progress.v1`，內容只有關卡 id、星星、完成旗標、次數與時間），關掉 App 再開仍在。資料不含姓名或年齡。

## Sub-features

- `stage-stars`：完成頁顯示 1–3 顆星（答錯 0 次 3 顆、1–2 次 2 顆、3 次以上 1 顆）。
- `persist`：看到完成頁後，不論按「再玩一次」或長按 X 離開，這局都已記為完成。
- `station-marks`：地圖站牌的完成標記來自這份進度，見 [station-map](./station-map.md)。
- `reset`：測試用 `-resetProgress` 清掉進度。

## How to get to it (user POV)

- 玩完 ep-6 一階 4 題，看到完成頁。此時進度已寫入；可按「再玩一次」，或長按 X 回地圖。

## Driving it with control-kideducation

- `record --flow find-car-complete-hold-exit`：打完一局、完成頁長按 X 回地圖，**再點同一站接到合體**——這是「寫入後重進接得上」的證據。
- `record --flow merge-cars-complete-hold-exit`：二階打完後長按 X 回地圖。這支到地圖就結束，只證明「寫入後走得掉」，沒有再點同一站。

## Gotchas

- 隱私宣告含 `NSPrivacyAccessedAPICategoryUserDefaults` 與 `CA92.1`。
- 還沒到完成頁就長按離開，這局不算完成。
- 完成頁的按鈕出現 0.8 秒後才生效，避免連點跳過星星；這段時間按鈕會變淡。兩階都一樣。
- 星星只升不降：重玩拿比較少的星不會覆蓋原本的紀錄，所以同一站連跑幾支流程之後，星數不代表這一次的表現。
- 寫入不只來自完成頁：Debug 的 `-completeOthers` 會把其他階直接標成完成並給 3 星（`station-last` 流程就靠它）。它只能準備前置狀態，不能當完成的證明。
- `-resetProgress` 是整個移除 `progress.v1`，連舊的解鎖等級、上次玩的關卡也一起回到預設，不是只清站別標記；清完仍停在地圖。
