# cakeShop

Windows + WSL(Ubuntu)에서 쓰는 개인 작업 환경 설정과 코드 리뷰용 작은 도구 모음이다.

| 폴더 | 내용 |
| --- | --- |
| `bin/` | `d`/`def`, `refs`: 코드에서 선언 위치와 쓰이는 곳 찾기 |
| `shell/bash_aliases` | `..`, `back` 같은 단축 명령과 `diff 브랜치` → diff-tui |
| `shell/bashrc.sh` | Starship 초기화, Windows Terminal에서 창을 나눌 때 같은 폴더로 열기 |
| `starship/starship.toml` | 아이콘 없이 글자로만 보이는 Starship 프롬프트 |
| `windows-terminal/` | Windows Terminal 설정(D2Coding 13pt, One Half Dark)과 적용 스크립트 |
| `install.sh` | 위 설정을 홈 폴더에 링크 |

## 새 컴퓨터에서 시작하기

### 1. 도구 설치

```bash
sudo apt update && sudo apt install -y git git-lfs tig ripgrep nano starship cargo rustc build-essential
git lfs install --skip-repo
```

diff-tui(`fru1tworld/fru1t-tui-utils`)는 Rust 1.88 이상이 필요하다. [diff-tui](https://github.com/fru1tworld/fru1t-tui-utils/tree/main/diff-tui)

```bash
git clone --depth 1 https://github.com/fru1tworld/fru1t-tui-utils.git ~/prj/personal/fru1t-tui-utils &&
  cargo install --locked --path ~/prj/personal/fru1t-tui-utils/diff-tui
```

Claude Code와 Cursor Agent CLI를 쓴다면 다음으로 설치한다. [Claude Code](https://code.claude.com/docs/en/overview) · [Cursor CLI](https://cursor.com/docs/cli/installation)

```bash
curl -fsSL https://claude.ai/install.sh | bash
curl -fsSL https://cursor.com/install | bash
```

### 2. 이 저장소 받고 링크하기

```bash
mkdir -p ~/prj/personal && cd ~/prj/personal
git clone https://github.com/tartelettie/cakeshop.git
~/prj/personal/cakeShop/install.sh
```

`install.sh`는 다음을 링크한다. 같은 자리에 원래 파일이 있으면 `<파일>.bak.<시각>`으로 옮겨 둔다. 여러 번 실행해도 된다.

| 저장소 파일 | 링크 위치 |
| --- | --- |
| `bin/*` | `~/.local/bin/` |
| `shell/bash_aliases` | `~/.bash_aliases` |
| `starship/starship.toml` | `~/.config/starship.toml` |

`~/.bashrc`에는 `shell/bashrc.sh`를 불러오는 한 줄을 추가한다. [Starship Bash 초기화](https://starship.rs/guide/) · [현재 폴더에서 창 분할](https://learn.microsoft.com/en-us/windows/terminal/tutorials/new-tab-same-directory)

링크이므로 홈 폴더에서 설정을 고치면 저장소 파일이 바로 바뀐다. 저장소에서 `git diff`로 확인하고 커밋한다. `~/.local/bin`은 Ubuntu 기본 `~/.profile`에서 `PATH`에 들어간다. 명령을 찾을 수 없으면 새 탭을 연다.

### 3. Windows Terminal

Windows Terminal 설정은 Windows 쪽 파일이라 링크하지 않고 복사한다. 스크립트는 현재 설정과의 차이를 먼저 보여 주고, 확인을 받은 뒤 백업하고 덮어쓴다.

```bash
~/prj/personal/cakeShop/windows-terminal/apply.sh          # 저장소 설정 → Windows Terminal
~/prj/personal/cakeShop/windows-terminal/apply.sh --save   # 현재 Windows Terminal 설정 → 저장소
```

D2Coding 글꼴은 따로 설치한다. 다른 컴퓨터의 Windows Terminal은 프로필 GUID가 다를 수 있다. 차이가 크면 덮어쓰지 말고 `Ctrl+,` → **프로필 → Ubuntu → 모양**에서 글꼴과 색 구성표만 맞춘다. [프로필 모양 설정](https://learn.microsoft.com/en-us/windows/terminal/customize-settings/profile-appearance)

## 자주 쓰는 명령

| 명령 | 동작 |
| --- | --- |
| `..` / `...` / `....` | 상위 1개 / 2개 / 3개 폴더로 이동 |
| `back` | 직전 폴더로 이동 |
| `diff 브랜치` | `diff-tui 브랜치`와 같다. 인자가 브랜치가 아니면 원래 `diff` 명령 |
| `tig status` | 변경 파일 목록. 파일에서 `Enter`를 누르면 diff 표시 |
| `tig` | 커밋 목록. 커밋에서 `Enter`를 누르면 diff 표시 |
| `explorer.exe .` | 현재 폴더를 Windows 탐색기로 열기 |
| `Alt+Shift+D` / `Alt+방향키` | Windows Terminal 창 분할 / 분할 창 사이 이동 |

Git과 빌드는 WSL 파일시스템(`~/prj`)에서 한다. `/mnt/c` 아래에서 작업하면 느리다. [WSL 파일 시스템](https://learn.microsoft.com/en-us/windows/wsl/filesystems)

## 코드 리뷰 흐름

### 1. 리뷰할 브랜치로 이동

```bash
cd ~/prj/<저장소>
git fetch && git checkout <브랜치>
```

`d`, `refs`는 지금 체크아웃된 파일에서 찾으므로 리뷰할 브랜치에 있어야 한다.

### 2. 왼쪽 창에서 diff-tui 열기

```bash
diff origin/main    # 바뀐 것만
diff empty          # 코드 전체 (모든 파일이 '추가'로 보인다)
```

`empty`는 파일이 하나도 없는 빈 브랜치다. 저장소마다 한 번 만들어 둔다. 작업 중인 파일은 건드리지 않는다.

```bash
git branch empty "$(git commit-tree "$(git hash-object -t tree /dev/null)" -m empty)"
```

diff-tui 안에서는 `v` 좌우/통합 보기, `b` 비교할 두 브랜치 선택, `t` 테스트 파일 표시, `q` 종료다.

### 3. 오른쪽 창에서 정의 찾기

`Alt+Shift+D`로 창을 나누고 `Alt+방향키`로 오간다.

```bash
d UserService        # 선언 위치. 후보가 하나면 바로 열고, 여러 개면 번호를 고른다
refs UserService     # 쓰이는 곳 목록 → 번호를 고르면 연다
d -p Foo.bar         # 목록만 출력. Foo.bar 는 bar 로 찾는다
```

- diff-tui에서 이름을 더블클릭 → `Ctrl+C` → 오른쪽 창에 `d ` 입력 → 마우스 오른쪽 클릭으로 붙여 넣기 → `Enter`.
- 파일은 `less`로 열린다. `/단어` 검색, `n` 다음 결과, `q` 닫기.
- VS Code로 열려면 `~/.bashrc`에 `export DEF_OPEN='code -g {file}:{line}'`을 넣는다. nano는 `'nano +{line} {file}'`.
- 현재 Git 저장소 루트에서 Kotlin, Java, TS/JS, SQL을 ripgrep으로 찾는다. 타입을 이해하는 IntelliJ와 달리 이름으로 찾으므로 같은 이름이 여러 곳에 있으면 후보가 모두 나온다.
- `d`, `def`, `refs`는 같은 스크립트(`bin/def`)다.

### 4. 끝나면

```bash
git checkout main
```

## 비공개 메모

`local/`은 `.gitignore`에 들어 있어 올라가지 않는다. 회사·프로젝트별 메모는 여기에 둔다.
