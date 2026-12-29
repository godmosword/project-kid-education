# 驗證基準線（模擬器）

更新：2026-12-29。對應 `main` 的 `172e93b`（#70）：十站、找注音與合體兩種玩法、「給大人」頁。Xcode 27.3，專用模擬器 `KidEducation-Verify`／iOS 27.0（1170×2532）。

這份只記錄**在模擬器上實際跑過、有工具輸出可以對照的結果**，不是送審授權，也不代表可以發布。實機、試玩、法務與商店資料都還沒做。接下來的順序見[先把首版送上架](../first-release-plan.md)，送審資料的缺口見[送審清單](app-store-submission.md)。

## 結果

| 項目 | 結果 | 說明 |
|---|---|---|
| App 單元測試 | 73／73 通過 | 用 `xcodebuild test -skip-testing:KidEducationUITests` 跑 |
| UI 流程 | 14／14 通過 | Feature Map 的全部流程，用 `control-kideducation record --flow` 逐條錄。影片放在 [#71](https://github.com/godmosword/project-kid-education/pull/71)。流程清單見[驗證地圖](../../.claude/skills/verify-kideducation/references/features/README.md) |
| 最大字級 | 3／3 通過 | `sim text-size --size ax2` 之後跑 `find-car-complete-hold-exit`、`merge-cars-complete-hold-exit`、`merge-cars-wrong-then-right`，跑完已改回 `default` |
| verify-kideducation 工具測試 | 111 項通過 | |
| 內容驗證 | 通過 | 16 個內容檔全部通過；validator 的 `--fixtures` 33 項全過 |
| GitHub 代跑試玩 | 11／11 段通過 | 2026-12-29 在 #70 的分支上跑，run 52502690884 |
| GitHub 的 `ios` 檢查 | `172e93b` 沒有跑到 | GitHub 排不到 macOS 機器而自動取消，不是測試失敗。`main` 最近 12 次有 5 次這樣 |
| Release build 檢查 | **沒有重跑** | 最近一次是 2026-12-25 的舊結果，當時還沒有地圖和十站，見[送審清單](app-store-submission.md)。送審前要對最終 Archive 重跑 |

## 這些結果證明不了什麼

- **聲音。** 截圖和影片都沒有聲音。單元測試只證明有沒有要求播放、先後順序對不對；唸得準不準要實機聽。
- **VoiceOver。** 模擬器打不開 VoiceOver。
- **iOS 17。** 專案宣告最低 17.0，但本機只有 iOS 27.0 的模擬器，沒有實際跑過。
- **其他尺寸。** 這次只用一種螢幕大小。375×667 最近一次是 2026-12-27 看的，見[系統狀態](../../.claude/skills/verify-kideducation/references/features/system-states.md)。
- **實機。** 還沒有任何實機結果。

## 還沒做

實機確認清單和孩子試玩清單都在[首版計畫](../first-release-plan.md)。送審資料、律師意見和商店截圖見[送審清單](app-store-submission.md)。
