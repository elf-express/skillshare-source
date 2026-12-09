# orca-vm：Orca per-workspace 環境（Vercel Sandbox）

讓 Orca 為每個 workspace 開一台用完即丟的 Vercel Sandbox：裡面有這個 repo、Orca headless server、`git`、`gh`、`skillshare`、Claude Code CLI。Recipe 定義在 repo 根目錄的 `orca.yaml`（`environmentRecipes` 的 `vercel-sandbox`），由 Orca 在使用者電腦上執行這裡的腳本。

連線方式是 Orca-server 模式：`create` 在 sandbox 裡啟動 `orca-ide serve`，把配對資訊（`pairingCode`）印給 Orca。

## 目前狀態（2026-12-10）

| 項目 | 狀態 |
| -- | -- |
| `orca vm recipe doctor vercel-sandbox`（靜態檢查） | 通過，無 warn |
| `remote/` 三支腳本 | 在本機 `amazonlinux:2023` 容器（arm64）實跑通過，含真的 `orca-ide serve` 印出 recipe JSON |
| `orca vm env doctor --run-setup`（在上述容器內） | 除 `agent.claude` 為 warn（尚未登入）外全部通過 |
| `create`／`suspend`／`resume`／`destroy`、base snapshot | 只用假的 `vercel` 指令接到上述容器測過流程與參數 |
| 真的 Vercel Sandbox | **尚未執行**：沒有 Vercel 帳號資訊，付費步驟未取得同意 |
| `orca vm recipe doctor vercel-sandbox --provision` | **尚未執行**（同上） |

所以下面「待確認」的項目在第一次真的建立快照與 `--provision` 時要逐項核對。

## 先決條件（使用者自己準備）

1. Vercel 帳號，方案允許 Sandbox。記下方案上限：Hobby 的 sandbox 單次最長 45 分鐘。
2. 安裝並登入 Vercel CLI：`npm i -g vercel`，再 `vercel login`（腳本以 68.9.0 的 `vercel sandbox --help` 為準）。
3. 決定 scope（team）與 project；region、vCPU 不指定時用 Vercel 的預設。
4. Git token：腳本依序讀 `GH_TOKEN`、`GITHUB_TOKEN`，都沒有時用 `gh auth token`。
5. Claude 帳號（訂閱或 Console）。
6. 本機有 `node`、`git`、`bash`（腳本相容 macOS 內建的 bash 3.2）。

## 建置順序

順序固定：登入快照從 base 快照開機，`create` 從登入快照開機。前兩步會產生費用。

```bash
# 1. base 快照（付費、需數分鐘）。第一次要給 scope 與 project，之後從 state 讀回。
ORCA_VERCEL_SCOPE=<team> ORCA_VERCEL_PROJECT=<project> scripts/orca-vm/vercel-base-snapshot.sh

# 2. 登入快照（付費、互動式）。必須自己在終端機執行，AI 無法代為操作：
#    它會在 sandbox 內執行 `claude auth login`，照畫面開網址、貼回代碼。
scripts/orca-vm/vercel-base-auth.sh

# 3. 靜態檢查（免費）
orca vm recipe doctor vercel-sandbox --json

# 4. 實機自我測試（付費）：create → 驗證回傳 JSON → destroy
orca vm recipe doctor vercel-sandbox --provision --json

# 5. 進到環境裡的終端機後
orca-ide vm env doctor --run-setup --json
```

Orca 的建立畫面只從**主要 checkout** 讀 `environmentRecipes`，所以這份 `orca.yaml` 要先進到主要 checkout 所在的分支，「Run on」才會出現 Vercel Sandbox。doctor 不受這個限制。

## 檔案

| 檔案 | 在哪裡執行 | 用途 |
| -- | -- | -- |
| `vercel-lib.sh` | 本機（被其他腳本 source） | 讀設定、組 `vercel sandbox` 參數、上傳並執行 remote 腳本、啟動 server |
| `vercel-base-snapshot.sh` | 本機，手動 | 建 base 快照 |
| `vercel-base-auth.sh` | 本機，手動、需要終端機 | 登入 Claude 後再做一層快照 |
| `vercel-create.sh`／`vercel-suspend.sh`／`vercel-resume.sh`／`vercel-destroy.sh` | 本機，由 Orca 呼叫 | Recipe 的四個生命週期 |
| `remote/base-install.sh` | sandbox 內 | 安裝套件、Orca server、skillshare、Claude Code CLI、git-guard，clone repo |
| `remote/sync-repo.sh` | sandbox 內 | 把主要 checkout 更新到 `repoRef` 最新 |
| `remote/start-serve.sh` | sandbox 內 | 啟動 `orca-ide serve --recipe-json` 並回傳 JSON |
| `vercel-state.example.json` | — | state 檔的欄位範例 |

每支腳本的 stdout 只放最後那一個 JSON，進度與錯誤一律走 stderr。

## State 檔

位置：`${XDG_CONFIG_HOME:-~/.config}/orca-vm/skillshare-source/vercel-state.json`，可用 `ORCA_VERCEL_STATE_FILE` 改。它**不在 repo 裡**：快照 id、scope、project 屬於個人的 Vercel 帳號，而且主要 checkout 與每個 worktree 都要讀到同一份。

每個設定的讀取順序是環境變數 → state → 內建預設：

| state 欄位 | 環境變數 | 預設 |
| -- | -- | -- |
| `snapshotId` | `ORCA_VERCEL_SNAPSHOT_ID` | 無；由兩支快照腳本寫入 |
| `authSourceSnapshotId` | — | 無；登入快照腳本寫入，`create` 靠它判斷映像已登入 |
| `scope`／`project` | `ORCA_VERCEL_SCOPE`／`ORCA_VERCEL_PROJECT` | 空白＝交給 Vercel CLI 自己的預設 |
| `region`／`vcpus` | `ORCA_VERCEL_REGION`／`ORCA_VERCEL_VCPUS` | 空白＝Vercel 預設 |
| `timeout` | `ORCA_VERCEL_TIMEOUT` | `30m`（Hobby 上限 45 分鐘內） |
| `snapshotExpiration` | `ORCA_VERCEL_SNAPSHOT_EXPIRATION` | `30d` |
| `port` | `ORCA_VERCEL_PORT` | `7331` |
| `repoUrl`／`repoRef` | `ORCA_VERCEL_REPO_URL`／`ORCA_VERCEL_REPO_REF` | 本 repo／`dev` |
| `projectRoot` | `ORCA_VERCEL_PROJECT_ROOT` | `/vercel/sandbox/skillshare-source` |

## 固定規則

1. **不把任何憑證寫進檔案。** Git token 只經 `vercel sandbox exec --env` 傳入。sandbox 裡 git 透過 `gh auth git-credential` 取得憑證，`gh` 從行程環境讀 `GH_TOKEN`，映像與 state 都不含 token。`merge_state` 會拒絕名稱像憑證的欄位。
2. **Orca server 跑過的機器不做快照。** server 第一次啟動會寫入身分（配對金鑰、裝置清單），做成快照後每個 workspace 都共用同一組。`base-install.sh` 與兩支快照腳本在快照前都會檢查 `~/.config/orca` 不存在，存在就中止。另外 `start-serve.sh` 以 `ORCA_INSTANCE_ID` 讓每台 sandbox 有自己的身分。
3. **失敗就清掉付費資源。** 快照腳本與 `create` 在建立 sandbox 前就掛好清理；清理失敗會明講要手動移除哪一台。
4. **`destroy` 只刪自己命名的 sandbox。** 名稱必須是 `orca-<recipe>-<instance>`，而且不是快照用的建置機；找不到時視為已刪除。`create` 失敗後 Orca 只給 instance id，`destroy` 會用同一套規則推回名稱。
5. **Orca server 版本與 checksum 釘在 `vercel-lib.sh`。** 升級時三個值一起改，並重建兩層快照。目前是 1.4.299，與撰寫時的桌面版相同。
6. **skillshare 版本讀 `.github/workflows/validate.yml` 的 `SKILLSHARE_VERSION`**，與 CI 同一個來源；checksum 取自該 release 的 `checksums.txt`。

## 安全上要知道的事

- `GH_TOKEN` 會留在 sandbox 內 Orca server 的行程環境裡（終端機繼承它，agent 才能 fetch／push／開 PR）。用 `gh auth token` 時那是你完整權限的 token；想縮小範圍就自己 export 一個只給這個 repo 的 fine-grained token 當 `GH_TOKEN`。
- Server 綁在 `0.0.0.0`，經 Vercel 的公開網域（`*.vercel.run`）對外。能連到的人都可以嘗試配對，擋住他們的是 `pairingCode`。Orca 文件建議走私有網路；這是用 Vercel Sandbox 當 provider 的既有取捨。`pairingCode` 等同密碼，不要貼到任何地方。
- 登入快照裡有 Claude 的登入狀態。能讀到那個 Vercel project 快照的人就能用它。
- `git-guard` 已裝進映像，sandbox 內一樣擋住對 `release`／`main`／`dev` 的推送。

## 待確認（第一次實機執行時核對）

- `vercel sandbox exec` 是否回傳遠端指令的 exit code。腳本在關鍵判斷用 sentinel 字串，不依賴它；但 `remote_run` 目前靠它讓失敗中止。
- `vercel sandbox domain`、`snapshot`、`list` 的實際輸出格式。解析是照說明文字與 Orca 指南寫的（`snap_…`、一行網域）。
- 對已停止的 sandbox 執行 `exec` 會不會自動開新 session（`resume` 靠這一點）。
- `exec` 結束後，背景的 Orca server 是否繼續存活。本機容器測試中 server 會自成一個 session，啟動器印完 JSON 就結束。
- sandbox 預設映像是不是 dnf 系（`base-install.sh` 只支援 dnf）、預設使用者能不能 `sudo`、全域 `npm install -g` 是否可寫。
- sandbox 名稱長度上限（腳本用 Orca 指南寫的 128）。
- 多台 sandbox 從同一份登入快照開機、共用同一組 Claude refresh token 時會不會互相讓對方失效；以及登入多久要重做一次。
- `timeout` 到期後 session 會被停掉，workspace 會斷線，需要 resume。Hobby 上限 45 分鐘對長任務偏短。
- 快照 30 天到期後 `create` 會失敗，要重建兩層快照，或把 `snapshotExpiration` 改成 `0`（不過期，持續計儲存費）。
- Windows：這些是 bash 腳本，Orca 在 Windows 上要經 Git Bash 才能執行，未測試。

## 疑難排解

| 現象 | 處理 |
| -- | -- |
| `snapshotId is missing` | 先跑 `vercel-base-snapshot.sh`，再跑 `vercel-base-auth.sh` |
| `snapshotId is not an authenticated image` | 還沒跑 `vercel-base-auth.sh` |
| `vercel is not on PATH` | 安裝 Vercel CLI；Orca 啟動腳本時用的是 Orca 的 `PATH` |
| `Orca user data exists … do not snapshot` | 那台機器跑過 server；刪掉重建，不要手動繞過 |
| `orca-ide serve exited before printing recipe JSON` | 看同一段 stderr 裡的 server log；`EADDRINUSE` 表示 port 被占用 |
| 環境裡 `agent.claude` 是 warn | 登入快照過期或沒做；`ORCA_VERCEL_REAUTH=1 scripts/orca-vm/vercel-base-auth.sh` |
| `--provision` 失敗 | 讀結果裡的 `provisionTranscript`，修腳本後重跑；確認 `vercel sandbox list --all` 沒有殘留的 `orca-*` |
