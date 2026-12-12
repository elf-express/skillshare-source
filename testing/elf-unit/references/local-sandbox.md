# 在本機 Docker Sandboxes 執行測試

適用於單元、整合、E2E 和 Allure 的本機測試。各 skill 的安裝、啟動服務、測試及產報告指令都在沙盒副本內執行。CI 不變。
`docker run`、Compose、Testcontainers 都無法取代外層沙盒。勿用舊的 `docker sandbox`、`--cloud` 或遠端環境。

## 1. 先檢查主機

- 需要支援本機虛擬化的環境、已安裝且已登入的 `sbx`。執行 `sbx version`、`sbx --no-input ls -q`，記錄版本並確認可連線。用 `sbx create --help`、`sbx exec --help`、`sbx rm --help` 和 `sbx cp --help` 核對旗標。
- 任一步失敗就停下，列出指令、退出碼、去敏錯誤與未執行項目。若為 `not signed in to Docker`，請使用者自行在主機執行 `sbx login`，再重驗。不得索取、讀取或代填 token，也不得回退到主機或其他執行環境。
- 用 `sbx settings get kit.shortcuts.shell` 確認沒有自訂 kit 覆寫內建 shell。檢查 `sbx secret ls --global` 的範圍和 `sbx policy ls`，代理可能代送憑證。若測試可使用個人或正式服務授權，或無法確認隔離，停止並回報。不可匯入秘密或修改全域設定來通過檢查。
- 若 `sbx policy ls` 顯示全域網路政策尚未初始化，請環境擁有者先依組織規範選擇政策（見 `sbx policy init --help`），再重驗。不得替使用者初始化。

## 2. 建立無掛載沙盒

以下為 Bash 範例。從空白暫存目錄操作，僅在上述檢查通過後執行。建立時不傳主機路徑，避免雙向寫入。每次用新名稱，建立失敗或名稱已存在時不得接手或刪除同名沙盒。

```bash
create_test_sandbox() {
  local id candidate
  id=$(uuidgen) || return $?
  candidate="elf-test-$id"
  sbx --no-input create --name "$candidate" --skills off --static-mcp none shell || return $?
  name=$candidate
  printf 'created=%s\n' "$name"
  sbx policy ls "$name" --wide
}
name=''
create_test_sandbox
```

若建立失敗（`name` 為空），立即停止，不執行後續命令。建立成功後再核對該沙盒的有效政策。若查詢失敗或不符合預期，直接進入清理。以下獨立冒煙測試不需要專案或帳密。從主機建立哨兵檔，驗證雙向隔離及退出碼傳遞。

```bash
(
  set -eu
  marker="$PWD/$name"
  test ! -e "/tmp/$name"
  printf 'host\n' > "$marker"
  sbx exec "$name" sh -c 'test ! -e "$1" && echo guest > "/tmp/$2" && test -f "/tmp/$2"' sh "$marker" "$name"
  test ! -e "/tmp/$name"
  test "$(cat "$marker")" = host
  rc=0
  sbx exec "$name" sh -c 'exit 7' || rc=$?
  printf 'expected=7 actual=%s\n' "$rc"
  test "$rc" -eq 7
)
```

冒煙測試應回傳 0，內含預期失敗 7。任一不符就停下並清理。這不算專案測試通過。

## 3. 只複製必要輸入並執行

1. 在 repo 外另建空白私有目錄 `stage`，依白名單保留相對路徑，逐檔複製本次原始碼、測試、必要設定、manifest 和 lockfile。包含要驗的未提交變更，記錄基準 SHA 與差異。檢查內容和路徑，不跟隨符號連結，不整包複製 repo。
2. 排除 `.git`、`.env*`、私鑰、含權杖的套件設定、瀏覽器登入狀態、快取、相依目錄及舊產物。不得傳入主機環境、家目錄、SSH agent 或主機 Docker socket。需要測試資料時在沙盒內建立拋棄式資料。
3. 在主機以 `stage` 指向已審核的副本。以下透過 stdin 解包，檔案由沙盒使用者建立。macOS 請用系統 tar 並排除 AppleDouble（`._*`）與延伸屬性，避免夾帶白名單外的主機中繼資料。先按 `elf-stack` 確認沙盒內有對應工具鏈，依 lockfile 還原依賴。缺工具、套件來源不允許或服務起不來就記為環境受阻，勿放寬主機政策。

```bash
(
  set -eo pipefail
  archive=(tar)
  if [[ $OSTYPE == darwin* ]]; then
    archive=(/usr/bin/tar --no-mac-metadata --no-xattrs)
  fi
  "${archive[@]}" -C "${stage:?set stage first}" -cf - . |
    sbx exec -i "$name" sh -c 'mkdir /tmp/project && cd /tmp/project && tar -xf -'
  sbx exec -w /tmp/project "$name" pnpm install --frozen-lockfile
  rc=0
  sbx exec -w /tmp/project "$name" pnpm exec vitest run --coverage || rc=$?
  printf 'test exit=%s\n' "$rc"
  exit "$rc"
)
```

依專案調整工作目錄與命令，例如 .NET 改用 `dotnet restore` 和原有的 `dotnet test`。每次執行後立即保存退出碼，勿讓報告或清理覆蓋它。`sbx exec` 無法啟動命令可能回傳 125，找不到命令可能回傳 127，須核對錯誤和 runner 輸出。

## 4. 收證與清理

- 成敗都記錄沙盒名稱、版本、實際指令、退出碼、通過／失敗／跳過數、覆蓋率與未跑原因。沒有 runner 統計就寫「未取得」，不要填零冒充通過。
- 刪除前先檢查報告、trace、截圖及日誌是否含秘密或個資。只將審核過的普通檔案複製到新的空目錄，如 `sbx cp "$name:/tmp/project/coverage/coverage-summary.json" "$out/"`（須已產生該檔並設定 `out`）。不得覆蓋工作樹。
- 即使失敗或中斷，也只對本次確認建立成功且仍由本次使用的名稱執行 `sbx rm --force "$name"`，再用 `sbx --no-input ls -q` 確認成功且名稱消失。清除本次暫存副本及哨兵，保留去敏證據。清理失敗另記退出碼與殘留名稱，不得批次刪除、prune 或 reset。

官方文件：[Shell](https://docs.docker.com/ai/sandboxes/agents/shell/) · [工作區](https://docs.docker.com/ai/sandboxes/usage/) · [代理憑證](https://docs.docker.com/ai/sandboxes/security/credentials/)
