#!/usr/bin/env bash
# 저장소의 settings.json 을 현재 Windows Terminal 설정과 비교한 뒤, 확인을 받고 덮어쓴다.
# 현재 설정은 settings.json.bak.<시각> 으로 백업한다.
# 반대로 현재 설정을 저장소에 담으려면: windows-terminal/apply.sh --save
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
win_user=$(cmd.exe /c 'echo %USERNAME%' 2>/dev/null | tr -d '\r')
target=$(ls -d /mnt/c/Users/"$win_user"/AppData/Local/Packages/Microsoft.WindowsTerminal_*/LocalState/settings.json 2>/dev/null | head -1)
[[ -n $target ]] || { echo "Windows Terminal settings.json 을 찾지 못했다." >&2; exit 1; }

if [[ ${1:-} == --save ]]; then
  cp "$target" "$here/settings.json"
  echo "저장: $target -> $here/settings.json"
  exit 0
fi

if diff -q "$target" "$here/settings.json" >/dev/null; then
  echo "현재 설정과 같다. 바꿀 것이 없다."; exit 0
fi
command diff -u "$target" "$here/settings.json" | ${PAGER:-less}
read -r -p "위 차이를 현재 설정에 적용할까요? [y/N] " ans
[[ $ans == y || $ans == Y ]] || { echo "취소"; exit 0; }
cp "$target" "$target.bak.$(date +%Y%m%d%H%M%S)"
cp "$here/settings.json" "$target"
echo "적용했다. 백업: $target.bak.*"
