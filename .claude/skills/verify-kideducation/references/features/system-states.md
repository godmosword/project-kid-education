# 系統狀態

進背景時會用中性圖示遮住畫面（`KidEducationApp` 的 `PrivacyCover`：米色底＋`character.book.closed.fill` 圖示，沒有任何文字或孩子的內容）。整個 App 的字級上限是 `accessibility2`（`KidEducationApp` 的 `.dynamicTypeSize(...DynamicTypeSize.accessibility2)`）。減少動態效果在二階整局已於 2026-12-27 在 375×667 實看：合體直接顯示結果，沒有跑進來的動畫。一階的減少動態效果與 VoiceOver 仍需後續驗證。

## Sub-features

- `background-cover`：進背景出現遮罩。
- `dynamic-type`：輔助使用字級下整階走得完。
- `voiceover-focus`：進場、換題、合體和完成頁，語音唸完後 VoiceOver 焦點移到題目、結果或「太棒了」。

## How to get to it (user POV)

- 打開 App 後切到背景（`background-cover`）。
- 在「設定 → 輔助使用 → 顯示與文字大小」把字級調到最大，再玩一局（`dynamic-type`）。

## Driving it with control-kideducation

- `background-cover`：needs-flow。`control-kideducation` 沒有把 App 切到背景的命令，`Flows.swift` 也還沒有背景流程，所以目前自動化到不了這個畫面（2026-12-26 確認）。
- `voiceover-focus`：模擬器打不開 VoiceOver，要實機看。什麼時候移到哪裡由單元測試 `GameFocusTests` 證明。
- `dynamic-type`：可證明。`control-kideducation sim text-size --size ax2`（accessibility-large）之後跑 `record --flow find-car-complete-hold-exit`、`merge-cars-complete-hold-exit` 與 `merge-cars-wrong-then-right`（卡片不會上下跳，只有大字級驗得到），錄完一定要 `sim text-size --size default` 改回來（doctor 的 text-size 會擋）。

## Gotchas

- 遮罩不再使用舊角色圖。
- VoiceOver 或切換控制選到 X 之後，點兩下就直接離開（提示是「馬上回地圖」）；1.5 秒長按只用來擋手指誤觸。
- 回到前景時找注音會自動重念目前這一題（`GameStore.resume`），完成慶祝頁不重念。
- 最大字級（ax2）在 375×667 上：一階改版前三張卡直排時，第三張會被切掉（2026-12-27 實測），所以改成一律上二下一。改後三張卡不用捲動就完整可見（2026-12-27 在 375×667 實看，一般字級和 ax2 都是）。
- 完成頁的三隻動物在輔助使用字級下會縮小（高 100 變 64 pt），375×667 才不用捲動。
- 二階在輔助使用字級下會改排版：題目區的大喇叭（`listen.play`）整個不顯示，車卡高度從 `Theme.optionCard` 降到 96 pt、內距縮小（`MergeCarsView` 的 `typeSize.isAccessibilitySize` 分支）。要重聽只剩頂列的 `unit.replay`。
- `snapshot` 沒有 `--round`／`--stage`，量不到一階第 2 題之後與二階的版面；要用 `record --flow` 的縮時影片或改用 375×667 的模擬器實看。
