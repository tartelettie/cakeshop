#!/usr/bin/env bash
# 이 저장소의 설정을 홈 폴더에 링크한다. 새 컴퓨터에서 clone 한 뒤 한 번 실행한다.
# 같은 자리에 원래 파일이 있으면 <파일>.bak.<시각> 으로 옮겨 두고 링크한다.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
stamp=$(date +%Y%m%d%H%M%S)

link() {
  local src=$1 dst=$2
  mkdir -p "$(dirname "$dst")"
  if [[ -L $dst && $(readlink "$dst") == "$src" ]]; then
    echo "이미 링크됨: $dst"; return
  fi
  if [[ -L $dst ]]; then
    rm "$dst"
  elif [[ -e $dst ]]; then
    mv "$dst" "$dst.bak.$stamp"
    echo "백업: $dst -> $dst.bak.$stamp"
  fi
  ln -s "$src" "$dst"
  echo "링크: $dst -> $src"
}

for f in "$here"/bin/*; do
  link "$f" "$HOME/.local/bin/$(basename "$f")"
done
link "$here/shell/bash_aliases" "$HOME/.bash_aliases"
link "$here/starship/starship.toml" "$HOME/.config/starship.toml"

line='[ -f ~/prj/personal/cakeShop/shell/bashrc.sh ] && . ~/prj/personal/cakeShop/shell/bashrc.sh'
if ! grep -qF "$line" "$HOME/.bashrc" 2>/dev/null; then
  printf '\n%s\n' "$line" >> "$HOME/.bashrc"
  echo "추가: ~/.bashrc 에 shell/bashrc.sh 불러오기"
fi

echo
echo "Windows Terminal 설정은 Windows 쪽 파일이라 링크하지 않는다. 필요하면 windows-terminal/apply.sh 를 실행한다."
echo "새 탭을 열거나 source ~/.bashrc 로 적용한다."
