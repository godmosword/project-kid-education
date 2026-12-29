#!/usr/bin/env bash
# 從標準輸入讀改動的檔名（一行一個），印出 true 或 false：要不要在 Mac 上建置 App 並跑單元測試。
# 只有「全部都是文件」才印 false；清單是空的、或有不認得的路徑，一律印 true。
set -euo pipefail

needs=false
count=0
while IFS= read -r path || [ -n "$path" ]; do
  [ -n "$path" ] || continue
  count=$((count + 1))
  case "$path" in
    # ParentGuideTests 會拿它和 App 內的隱私文字逐句比對。
    docs/release/privacy-policy.md) needs=true ;;
    docs/* | .claude/*.md) ;;
    */*) needs=true ;;
    *.md) ;;
    *) needs=true ;;
  esac
done
[ "$count" -gt 0 ] || needs=true
echo "$needs"
