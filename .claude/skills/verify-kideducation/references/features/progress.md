# 本機進度

完成一局找注音或車車合體會給星星與完成頁。兩階分開記（`ep_06.find_car`、`ep_06.merge_cars`）。看到完成頁時就寫入進度，語音唸「這一局完成了，你真棒」，再說下一步按哪裡（例如「按上面橘色的按鈕，玩合體」）。進度只存在這台裝置的 UserDefaults，關掉 App 再開仍在。資料不含姓名或年齡。

## Sub-features

- `stage-stars`：完成頁顯示 1–3 顆星。
- `persist`：看到完成頁後，不論按「再玩一次」或長按 X 離開，這局都已記為完成。
- `station-marks`：地圖站牌的完成標記來自這份進度，見 [station-map](./station-map.md)。
- `reset`：測試用 `-resetProgress` 清除進度與貼紙簿，仍停在地圖。

## How to get to it (user POV)

- 玩完 ep-6 一階 4 題，看到完成頁。此時進度已寫入；可按「再玩一次」，或長按 X 回地圖。

## Driving it with control-kideducation

- `record --flow find-car-complete-hold-exit`：打完一局、完成頁長按 X 回地圖，再點同一站接到合體。
- `record --flow merge-cars-complete-hold-exit`：二階同樣的路徑。

## Gotchas

- 隱私宣告含 `NSPrivacyAccessedAPICategoryUserDefaults` 與 `CA92.1`。
- 還沒到完成頁就長按離開，這局不算完成。
- 語音說的是「上面橘色的按鈕」，所以完成頁往前走的按鈕一定要在上面、而且是橘色；改位置或顏色要一起改 `GuideLine.swift`。
- 完成頁的按鈕出現 0.8 秒後才生效，避免連點跳過星星；這段時間按鈕會變淡。
