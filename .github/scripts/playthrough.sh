#!/bin/bash
# 在專用模擬器上玩過十站、App 圖示和「給大人」頁，每段各錄一支影片（給 .github/workflows/playthrough.yml 用）。
# 前提：control-kideducation 已經開好模擬器、build --for-testing。輸出放在第一個參數的資料夾。
# 一段失敗不會中斷後面的；最後只要有一段失敗就以 1 結束。
set -uo pipefail

out=$1
repo=$(cd "$(dirname "$0")/../.." && pwd)
udid=$(xcrun simctl list devices -j | python3 -c '
import json, sys
print(next(d["udid"] for ds in json.load(sys.stdin)["devices"].values() for d in ds if d["name"] == "KidEducation-Verify"))')
mkdir -p "$out/videos" "$out/shots" "$out/logs"
summary="$out/summary.md"
printf '| 段落 | 結果 | 秒數 |\n|---|---|---|\n' > "$summary"
failed=0

# play <名稱> <測試類別> [站的 id]
play() {
  local name=$1 class=$2 station=${3:-} started=$SECONDS result=通過 recorder
  xcrun simctl io "$udid" recordVideo --codec=h264 --force "$out/videos/$name.mp4" 2> "$out/logs/$name-video.log" &
  recorder=$!
  # 錄影開始後才跑測試；最多等 20 秒
  for _ in $(seq 40); do grep -q "Recording started" "$out/logs/$name-video.log" && break; sleep 0.5; done
  # macOS 沒有 timeout：用 perl 的 alarm，7 分鐘還沒結束就停掉這一段
  if ! (cd "$repo/app" && TEST_RUNNER_KIDEDUCATION_STATION="$station" \
      TEST_RUNNER_KIDEDUCATION_EPISODES="$repo/content/episodes" \
      TEST_RUNNER_KIDEDUCATION_SHOTS="$out/shots" \
      perl -e 'alarm shift; exec @ARGV' 420 \
      xcodebuild test-without-building -project KidEducation.xcodeproj -scheme KidEducation \
      -destination "id=$udid" -derivedDataPath build -collect-test-diagnostics never \
      "-only-testing:KidEducationUITests/$class") > "$out/logs/$name.log" 2>&1; then
    result=失敗
  # 被略過或沒跑到的測試，xcodebuild 也會回報成功
  elif ! grep -qE "Test [Cc]ase .*$class.* passed" "$out/logs/$name.log"; then
    result=沒跑到
  fi
  kill -INT "$recorder" 2>/dev/null
  wait "$recorder"
  [ -s "$out/videos/$name.mp4" ] || result="${result}，沒有影片"
  [ "$result" = 通過 ] || { failed=1; grep -E "error:|Test [Cc]ase" "$out/logs/$name.log" | tail -20; }
  echo "${name}：${result}（$((SECONDS - started)) 秒）"
  echo "| $name | $result | $((SECONDS - started)) |" >> "$summary"
}

play icon-and-parent-guide TourIconAndParentGuide
number=0
while read -r id; do
  number=$((number + 1))
  play "$(printf 'station-%02d' "$number")" TourStation "$id"
done < <(python3 -c 'import json, sys; print("\n".join(json.load(open(sys.argv[1]))["episodes"]))' "$repo/content/episodes/index.json")

exit "$failed"
