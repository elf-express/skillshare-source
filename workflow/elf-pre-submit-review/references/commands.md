# 指令速查（提交前逐專案審查）

> 以下指令皆已在本機（macOS／Git Bash）實測。先取得 `$BASE`，再往下用。

## 1. 找出工作區有哪些專案

```bash
# 多個 repo：看每個 repo 的根
find . -maxdepth 3 -name .git -exec dirname {} \;

# monorepo：看 workspace／solution／crate 清單
ls pnpm-workspace.yaml *.slnx Cargo.toml 2>/dev/null
```

逐個專案進去確認是不是 git repo：

```bash
git rev-parse --show-toplevel        # 在專案內執行；失敗代表不在 git repo
git rev-parse --is-inside-work-tree  # true / false
```

## 2. 取基準（三種時機）

```bash
# 開 PR/MR 前（預設）
BASE=$(git merge-base HEAD origin/dev)       # 或 origin/main、實際目標分支

# push 前
BASE=$(git rev-parse '@{u}')                 # 沒有 upstream 時改用遠端預設分支的 merge-base

# 遠端預設分支
git symbolic-ref refs/remotes/origin/HEAD

# commit 前
BASE=HEAD
```

## 3. 改動清單（含改名／刪除；非 ASCII 檔名要關掉 quotepath）

```bash
git -c core.quotepath=off diff --name-status "$BASE"
git -c core.quotepath=off diff -z --name-only "$BASE" | tr '\0' '\n'

# 未追蹤檔案（不論哪個時機都要補）
git ls-files --others --exclude-standard
```

## 4. 規模統計

```bash
git -c core.quotepath=off diff --numstat "$BASE" \
  | awk '{a+=$1; d+=$2} END {printf "files=%d +%d -%d\n", NR, a, d}'
```

`--numstat` 不含未追蹤檔；規模統計要把未追蹤檔的檔案數另外加上。檔案數 > 40 時，只深入高風險檔，其餘列「未涵蓋」，結論給 `待決定`。

## 5. diff（先看輪廓，再讀關鍵檔）

```bash
git -c core.quotepath=off diff -U0 "$BASE"
git -c core.quotepath=off diff "$BASE" -- <path>
```

## 6. commit 意圖

```bash
git log --oneline "$BASE"..HEAD
```

## 7. 敏感資訊掃描（追蹤檔＋未追蹤檔；二進位自動略過）

```bash
{ git -c core.quotepath=off diff -z --name-only "$BASE"; \
  git ls-files -z --others --exclude-standard; } \
| xargs -0 -I{} sh -c 'test -f "$1" && grep -HIniE "api[_-]?key|secret|token|passw(or)?d|private[ _-]?key|BEGIN [A-Z ]*PRIVATE KEY|sk-[A-Za-z0-9_-]{8,}|AKIA[0-9A-Z]{16}|postgres(ql)?://[^ ]*:[^ @]+@" -- "$1" || true' _ {}
```

掃到疑似憑證時只記 `檔案:行` 與類型，**不要把值寫進回報、指令歷史或 PR**；後續追查用遮罩後的片段。

## 8. 環境檔是否被納入版控

```bash
git -c core.quotepath=off ls-files | grep -nE '(^|/)\.env' || echo 'none'
```

## 9. 依賴檔、schema／migration 是否改動

```bash
git -c core.quotepath=off diff --name-only "$BASE" \
  | grep -iE '(package\.json|pnpm-lock|package-lock|yarn\.lock|Directory\.Packages\.props|\.csproj|Cargo\.(toml|lock)|pyproject\.toml|requirements.*\.txt|go\.(mod|sum))' || true

git -c core.quotepath=off diff --name-only "$BASE" \
  | grep -iE '(migration|schema|\.sql$)' || true
```

## 10. 憑證事件追查（只在使用者決定前需要）

```bash
# 是否已被 commit：用遮罩後的片段查，不要把完整值放進指令歷史
git log --oneline -S '<片段>'

# 是否已推到遠端
git log origin/<branch> -- <path>
```

## 11. 已知陷阱

- 非 ASCII 檔名預設會被 git 加上引號與八進位轉義，`grep`／`test -f` 會找不到檔 → 一律加 `-c core.quotepath=off` 並用 `-z`。
- BSD grep 不支援 `(?i)` 這種行內旗標；大小寫不敏感要用 `-i`。
- 改名（含 `git diff -M`）有時仍會顯示成 `D` + `A`；用內容比對確認是否僅為改名，不要據此判定「檔案被刪」。
- `git diff <base>` 已包含未提交與未 stage 的改動；不要再重複加 `HEAD`。
- `git diff --numstat` 不含未追蹤檔，規模統計要另外加。
