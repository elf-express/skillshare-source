# 選擇測試主機並在該處的 Docker Sandboxes 執行

適用於單元、整合、E2E 和 Allure 的開發測試。各 skill 的安裝、啟動服務、測試及產報告指令都在沙盒副本內執行。CI 不變。

## 0. 先選執行位置，再檢查 sbx

同一輪只選一次。Orca 遠端決定在哪台機器執行，該機器上的 `sbx` 負責隔離。不得先探測開發機的 Docker 再選位置。

| 情境 | 執行位置 |
|---|---|
| 確認開發工具不是 Orca | 沿用本機 sbx，直接到 §1 |
| 已在該專案獲准的 Orca 遠端工作區 | 留在該處進入 §1，不再跳轉或重新搜尋別台主機 |
| 在開發機使用 Orca，查到可用的專案遠端 | 優先進入該遠端工作區，在遠端執行 §1–4 |
| 在開發機使用 Orca，完整查詢成功且確認無專案遠端 | 才可在開發機執行 §1–4 |
| 位置不明、查詢失敗、設定未就緒、離線、權限不足或無法隔離 | 停下回報，列出未跑項目。不得當成沒有遠端或改在開發機跑 |

### 先辨識目前工作階段

- 以使用者明示、IDE 顯示的工作階段來源或派工紀錄判斷。若明確是獨立終端或其他 IDE 直接啟動，且未由 Orca 管理，直接走非 Orca 本機流程，不要求安裝或查詢 Orca。單看 agent 名稱、環境變數或 CLI 是否存在都不足以判斷。來源矛盾或不明時請發起者確認。
- 若由 Orca 管理，先從發起端的工作區詳情或派工紀錄核對目前終端所屬工作區、專案及執行主機。發起端的 `address.environment` 指向配對伺服器，或該工作區的 `hostId` 對應專案 SSH 設定，且目前就在該工作區終端執行，便視為已在遠端。即使該端自稱 `local`，也不再次跳轉。只設定了 CLI 的查詢目標不代表終端已在遠端。
- 依使用者授權、專案測試規範或本次派工指定的測試工作區核對用途。`ready` 不代表獲准在該機器上測試。若只知道它是部署機或無法確認用途，停止並回報。

### 從開發機確認 Orca 專案遠端

1. 以 `orca-cli` 指引解析 CLI（下文以 `orca` 表示）。`local` 指回答查詢的 Orca 所在機器。
2. 在開發機的 Orca 工作區執行以下唯讀查詢。從 `result.worktree` 取得 `projectId`，核對目前的 `projectHostSetupId`。從 `result.hosts` 取得每個 `kind=environment` 的 `id`，逐一代入。每次都要確認退出碼 0、`ok=true` 和完整結果。

   ```bash
   orca worktree current --environment local --json
   orca host list --json
   orca project setups --environment local --project "$projectId" --json
   # 每個配對伺服器各查一次
   orca project setups --environment "$environmentId" --project "$projectId" --json
   ```

3. 按查詢來源、`result.setups[].projectId`、`hostId` 和設定 `id` 核對同一專案與獲准的測試用途。配對伺服器回覆的 `hostId=local` 是該遠端。Orca 管理的 SSH 目標須有對應的專案設定（`hostId=ssh:<id>`）及授權，並核對連線狀態。單有 SSH 位址、配對、Git remote 或 `orca.yaml` recipe 不足以認定為專案遠端。共用 SSH 主機仍須使用該處的 sbx 隔離，勿自行 SSH、建立雲端環境或在部署機試跑。
4. 必須先比對專案，再檢查 `setupState=ready`、可連線及權限。不得先濾掉離線、無權限或未就緒的設定再判定清單空白。若專案識別跨端無法對應、查詢不完整、已知設定與清單矛盾，或多個候選無法依專案指定選定，停止並回報。
5. 用 `orca worktree list --environment "$environmentId" --repo "id:$repoId" --json` 查該設定的工作區（`repoId` 取自目標設定，開發機管理的 SSH 用 `environmentId=local`）。用清單列出的 `identity.key` 執行 `orca worktree show --environment "$environmentId" --worktree "identity:$key" --json` 取得位址。若遠端工作區未列出 `projectId`，須以該端相符的專案設定和 `repoId` 核對。確認工作區與本次版本後，透過 Orca 在該工作區的專用終端執行後續步驟，例如以目標工作區的 `address.worktree` 作為 `selector`，執行 `orca terminal create --environment "$environmentId" --worktree "$selector" --json`。不得將 `current` 傳給配對端，也不得把開啟終端成功當成測試通過。無合適工作區或缺少本次變更（含未提交差異）時停下回報，不測舊版、不覆寫他人的工作樹。

Orca 工作區就緒只代表專案可用。即使遠端已裝 Docker Engine 或 Compose，也要另驗 sbx、虛擬化與執行權限。不要自行安裝服務、提權或修改部署機。已另獲授權準備 Ubuntu 測試主機時，依團隊 skill `workflow__elf-orca-remote` 操作。

## 1. 檢查選定主機

以下「主機」一律指 §0 選定的執行端，包含該處的暫存目錄、登入狀態與清理。不得轉送開發機憑證。勿用 `sbx --cloud`、舊的 `docker sandbox` 或遠端 Docker daemon。`docker run`、Compose、Testcontainers 都無法取代外層沙盒。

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

- 成敗都記錄選址依據、去識別化的執行位置、沙盒名稱、版本、實際指令、退出碼、通過／失敗／跳過數、覆蓋率與未跑原因。沒有 runner 統計就寫「未取得」，不要填零冒充通過。
- 刪除前先檢查報告、trace、截圖及日誌是否含秘密或個資。只將審核過的普通檔案複製到新的空目錄，如 `sbx cp "$name:/tmp/project/coverage/coverage-summary.json" "$out/"`（須已產生該檔並設定 `out`）。不得覆蓋工作樹。
- 即使失敗或中斷，也只對本次確認建立成功且仍由本次使用的名稱執行 `sbx rm --force "$name"`，再用 `sbx --no-input ls -q` 確認成功且名稱消失。清除本次暫存副本及哨兵，保留去敏證據。清理失敗另記退出碼與殘留名稱，不得批次刪除、prune 或 reset。

官方文件：[Shell](https://docs.docker.com/ai/sandboxes/agents/shell/) · [工作區](https://docs.docker.com/ai/sandboxes/usage/) · [代理憑證](https://docs.docker.com/ai/sandboxes/security/credentials/)
