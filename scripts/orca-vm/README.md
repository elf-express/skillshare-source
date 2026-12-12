# orca-vm：Orca per-workspace 環境（Vercel Sandbox／SSH host）

讓 Orca 的 workspace 跑在遠端機器上。Recipe 定義在 repo 根目錄的 `orca.yaml`（`environmentRecipes`），由 Orca 在使用者電腦上執行這裡的腳本。

要在已授權的 Ubuntu 遠端工作區跑測試，先看[部署 skill](../../workflow/elf-orca-remote/SKILL.md) 與 [Ubuntu 測試主機](#ubuntu-測試主機)。兩個 recipe 都不會自動安裝測試工具或修改帳號。

`orca.yaml` 有兩個 recipe，互不影響，建立 workspace 時在「Run on」擇一：

| Recipe | 機器 | 連線方式 | 說明 |
| -- | -- | -- | -- |
| `vercel-sandbox` | 每個 workspace 一台用完即丟的 Vercel Sandbox | Orca-server（`pairingCode`） | 本文件「SSH host」一節以前的全部內容 |
| `ssh-host` | 你自己網路上既有的一台機器（例如同網段的 VM），所有 workspace 共用 | SSH（Orca 自己連進去） | 「[SSH host](#ssh-host)」一節 |

`vercel-sandbox` 的 sandbox 裡有這個 repo、Orca headless server、`git`、`gh`、`skillshare`、Claude Code CLI；`create` 在 sandbox 裡啟動 `orca-ide serve`，把配對資訊（`pairingCode`）印給 Orca。

## 目前狀態（2026-12-11）

| 項目 | 狀態 |
| -- | -- |
| `orca vm recipe doctor vercel-sandbox`（靜態檢查） | 通過，無 warn |
| `remote/` 三支腳本的 dnf 路徑 | 2026-12-10 在本機 `amazonlinux:2023` 容器（arm64）實跑通過；之後 `base-install.sh` 加了 apt 分支，dnf 分支沒有重跑 |
| base 快照（`vercel-base-snapshot.sh`） | 2026-12-10 在真的 Vercel Sandbox（Ubuntu 26.04、x64）建成；建置用的 sandbox 已自動移除 |
| 登入快照（`vercel-base-auth.sh`） | 2026-12-10 由使用者在終端機完成 |
| `create`／`suspend`／`resume`／`destroy` | 在真的 Vercel Sandbox 逐一實跑通過：resume 後檔案還在、server 重新啟動、配對碼更新、Claude 仍是登入狀態；destroy 重跑一次視為已刪除；模擬「sandbox 已刪、快照沒刪」後重跑 destroy，會把剩下的快照刪掉（2026-12-11） |
| `orca-ide vm env doctor --run-setup`（真的 sandbox 內） | exit 0；7 項 pass，`agent.codex` 為 warn（映像內建 Codex，本 recipe 不使用，未登入屬預期） |
| `orca vm recipe doctor vercel-sandbox --provision` | 2026-12-10 通過：9 項全 pass，結束後沒有殘留的 sandbox |
| 用 Orca 畫面實際建立 workspace 並在裡面跑 agent | **尚未執行** |

## 先決條件（使用者自己準備）

1. Vercel 帳號，方案允許 Sandbox。記下方案上限：Hobby 的 sandbox 單次最長 45 分鐘。
2. 安裝並登入 Vercel CLI：`npm i -g vercel`，再 `vercel login`（腳本以 68.9.0 的 `vercel sandbox --help` 為準）。
3. 決定 scope（team）與 project。第一次建 base 快照時兩者都要用環境變數給：實測 CLI 在沒有連結 project 的目錄裡不會自己推斷，會直接報錯。腳本本身不檢查這兩項，空白時原樣交給 CLI。region、vCPU 不指定時用 Vercel 的預設。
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
| `ssh-create.sh` | 本機，由 Orca 呼叫 | `ssh-host` recipe 的 `create`（見「SSH host」） |
| `ssh-state.example.json` | — | `ssh-host` 的 state 欄位範例 |

每支腳本的 stdout 只放最後那一個 JSON，進度與錯誤一律走 stderr。

## State 檔

位置：`${XDG_CONFIG_HOME:-~/.config}/orca-vm/skillshare-source/vercel-state.json`，可用 `ORCA_VERCEL_STATE_FILE` 改。它**不在 repo 裡**：快照 id、scope、project 屬於個人的 Vercel 帳號，而且主要 checkout 與每個 worktree 都要讀到同一份。

每個設定的讀取順序是環境變數 → state → 內建預設：

| state 欄位 | 環境變數 | 預設 |
| -- | -- | -- |
| `snapshotId` | `ORCA_VERCEL_SNAPSHOT_ID` | 無；由兩支快照腳本寫入 |
| `authSourceSnapshotId` | — | 無；登入快照腳本寫入，`create` 靠它判斷映像已登入 |
| `scope`／`project` | `ORCA_VERCEL_SCOPE`／`ORCA_VERCEL_PROJECT` | 無；空白時不帶 `--scope`／`--project`，實測 CLI 會報錯而不是用預設 |
| `region`／`vcpus` | `ORCA_VERCEL_REGION`／`ORCA_VERCEL_VCPUS` | 空白＝Vercel 預設 |
| `timeout` | `ORCA_VERCEL_TIMEOUT` | `30m`（Hobby 上限 45 分鐘，Pro／Enterprise 上限 24 小時） |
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

## 已在實機確認（2026-12-10，Vercel CLI 68.9.0）

- sandbox 預設映像是 Ubuntu 26.04（apt），不是 dnf 系；`base-install.sh` 兩種都支援，只安裝缺少的套件。
- 映像已內建 `git`、`gh`、`node` v24、`npm`、`python3`、`curl`、bash 5.3；預設使用者 `ubuntu` 可免密碼 `sudo`，`HOME` 是 `/vercel`，全域 npm 目錄（`/vercel/.global/npm`）可寫。
- `vercel sandbox exec` 會回傳遠端指令的 exit code：遠端腳本以 1 結束時，本機腳本跟著中止並移除 sandbox。
- `vercel sandbox snapshot --stop` 的輸出含 `snap_…`，腳本解析得到快照 id。
- `vercel sandbox` 不會自己推斷 scope／project，兩者都要給（第一次用環境變數，之後從 state 讀回）。
- `vercel sandbox domain` 印出一行 `https://sb-….vercel.run`；`list --all --name-prefix` 找得到已停止的 sandbox。
- 對已停止的 sandbox 執行 `exec` 會開新 session，檔案系統還原；`exec` 結束後背景的 Orca server 繼續存活。
- sandbox 的 session 每停止一次（`suspend`、timeout）就產生一份約 1.3 GiB 的快照。刪除 sandbox 不會刪掉它們，`remove --delete-orphan-snapshots` 實測也沒刪；所以 `destroy` 會先列出該 sandbox 自己的快照，把 id 記到 state 檔旁的 `pending-snapshot-deletes/<sandbox 名稱>`，刪除 sandbox 後逐一刪掉；全部刪完才移除那個檔案。中途失敗時重跑 `destroy` 會從這個檔案接著刪。state 裡的兩層映像快照不刪；state 檔存在但不是合法 JSON 時，每支腳本一開始就中止，不做任何事。
- `create` 用 `--keep-last-snapshots 1` 建立 sandbox：同一個 workspace 停止多次，也只保留最新一份快照，舊的在新快照產生時立即被淘汰。實測兩次 suspend／resume 後只剩一份，檔案內容與 Claude 登入都還在。被淘汰的快照仍會以 `deleted` 狀態出現在 `snapshots list`，`destroy` 會略過它們（再刪一次會報錯）。兩層映像快照不受這個設定影響：兩次 suspend 之後，仍能用同一個 `snapshotId` 建立新的 sandbox。
- 快照的 30 天期限從「最後一次使用」起算，每次用它建立 sandbox 都會重新計時（[Vercel 文件](https://vercel.com/docs/sandbox/pricing)）；單一 session 上限 Hobby 45 分鐘、Pro／Enterprise 24 小時，`timeout` 是運行時間上限，不是閒置時間。

## 待確認（第一次實機執行時核對）

- `npm install -g @anthropic-ai/claude-code` 在 sandbox 的 npm 上會警告 postinstall 腳本未被允許執行；`claude --version`、登入與 `claude auth status` 都正常；在裡面實際跑 agent 還沒驗證。
- sandbox 名稱長度上限（腳本用 Orca 指南寫的 128）。
- 多台 sandbox 從同一份登入快照開機、共用同一組 Claude refresh token 時會不會互相讓對方失效；以及登入多久要重做一次。
- `timeout` 到期後 session 會被停掉，workspace 會斷線，需要 resume；agent 工作中也一樣。預設 `30m`，Pro 可在 state 把 `timeout` 調到最高 `24h`。sandbox 運行期間即使閒置也按配置的記憶體計費，調長後用完要記得 suspend 或刪除。
- 兩層映像快照連續 30 天沒被用來建立 sandbox 就會到期，之後 `create` 會失敗，要重建兩層快照，或把 `snapshotExpiration` 改成 `0`（不過期，持續計儲存費）。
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

## SSH host

`ssh-host` recipe 用在你自己網路上既有的機器，例如與電腦同網段的 VM。不需要 Vercel 帳號，電腦與那台機器都不用裝 Vercel CLI，也不產生費用。

與 `vercel-sandbox` 不同的地方：

- **機器是共用的。** 每個 workspace 拿到的是同一台機器、同一個 `projectRoot`，不是一台新機器。腳本自己不建立 worktree；Orca 連上後怎麼為各個 workspace 安排 worktree 還沒實測（見本節「待確認」）。Recipe 不建立、也不刪除機器，所以 `orca.yaml` 寫 `destroy: none`，沒有 `suspend`／`resume`。
- **機器上不跑 Orca server。** `ssh-create.sh` 只確認 repo 在機器上，然後把 SSH 連線資訊印給 Orca，由 Orca 自己用 SSH 連進去。沒有 `pairingCode`，也不用對外開 port。
- **不傳任何憑證。** 機器上的 git 用機器自己設定好的憑證，腳本不會把電腦上的 token 帶過去。

### 目前狀態（2026-12-10）

| 項目 | 狀態 |
| -- | -- |
| `orca vm recipe doctor ssh-host`（靜態檢查） | 通過；`recipe.destroy` 是 warn（`destroy: none`，共用機器不刪除，屬預期） |
| `orca vm recipe doctor ssh-host --provision` | 對本機 `amazonlinux:2023` 容器（跑 `sshd`）通過，回傳的 `connection` 被 Orca 接受；`recipe.destroy.run` 是 warn（同上） |
| `ssh-create.sh` | 以 macOS 內建 bash 3.2 實跑。對容器：第一次 clone、host key 未知時拒絕連線、設定缺漏時中止。對真的 VM（2026-12-11）：乾淨且落後時快轉、有未推送的本地 commit 時不動、停在別的分支時不動、有未提交變更時不動 |
| 真的 VM（Ubuntu 26.04、x86_64，同網段） | 2026-12-11：`--provision` exit 0（5 pass、2 個 `destroy` warn）；VM 上 `orca-ide vm env doctor --run-setup` exit 0，6 項全 pass（含 `agent.claude` 已登入、fetch、push dry run、setup） |
| 用 Orca 畫面建立 workspace 並在裡面跑 agent | **尚未執行** |

### 一次性準備（自己在機器上做）

1. 電腦能用金鑰免密碼登入：`ssh <username>@<host>`。
2. 把機器的 host key 記進電腦的 `~/.ssh/known_hosts`。先在機器的主控台執行 `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub` 取得指紋，再從電腦 `ssh` 一次並核對畫面上的指紋。腳本用 `StrictHostKeyChecking=yes`，host key 未知或改變時一律拒絕。
3. 機器上安裝 `git`、`node`、`python3`、bash 4 以上、`gh`、`skillshare`（版本同 `.github/workflows/validate.yml` 的 `SKILLSHARE_VERSION`）、Claude Code CLI。Ubuntu 上實際用過的做法：
   - 需要 sudo 的只有 `sudo apt install -y nodejs npm gh`。
   - `skillshare`：從該版本的 release 下載 `skillshare_<版本>_linux_amd64.tar.gz`，用同一個 release 的 `checksums.txt` 驗證後放到 `~/.local/bin`。
   - Claude Code CLI：`npm config set prefix ~/.local`，再 `npm install -g @anthropic-ai/claude-code`，不需要 sudo。
   - Ubuntu 只在登入當下 `~/.local/bin` 已存在時才把它加進 `PATH`。第一次建立這個目錄後，已經開著的終端機要 `source ~/.profile` 或重新登入，否則會出現 `claude: command not found`。
4. 機器上設定 git 憑證：`gh auth login`，再 `gh auth setup-git`。只裝 `gh` 不算登入。
5. 機器上登入 Claude：`ssh -t <username>@<host> 'bash -lc "claude auth login"'`。互動式，AI 無法代做。機器沒有瀏覽器時，`gh` 與 `claude` 都會回報開啟瀏覽器失敗，把畫面上的網址拿到自己電腦的瀏覽器打開即可。
6. clone 完成後在機器上執行一次 `sh scripts/git-guard/install.sh`，擋住對 `release`／`main`／`dev` 的推送。

### State 檔

位置：`${XDG_CONFIG_HOME:-~/.config}/orca-vm/skillshare-source/ssh-state.json`，可用 `ORCA_SSH_STATE_FILE` 改。它不在 repo 裡。從 `ssh-state.example.json` 複製過去再填。讀取順序同樣是環境變數 → state → 內建預設。

| state 欄位 | 環境變數 | 預設 |
| -- | -- | -- |
| `host` | `ORCA_SSH_HOST` | 無，必填 |
| `username` | `ORCA_SSH_USER` | 無，必填 |
| `projectRoot` | `ORCA_SSH_PROJECT_ROOT` | 無，必填；機器上的絕對路徑 |
| `port` | `ORCA_SSH_PORT` | `22` |
| `label` | `ORCA_SSH_LABEL` | 同 `host` |
| `identityFile` | `ORCA_SSH_IDENTITY_FILE` | 空白＝用 ssh-agent 或 `~/.ssh/config`；可寫 `~/…` 或絕對路徑 |
| `jumpHost`／`proxyCommand` | `ORCA_SSH_JUMP_HOST`／`ORCA_SSH_PROXY_COMMAND` | 空白；同網段不需要。兩者只能擇一 |
| `repoUrl`／`repoRef` | `ORCA_SSH_REPO_URL`／`ORCA_SSH_REPO_REF` | 本 repo／`dev` |

`host`、`username`、`projectRoot` 沒有預設值，缺了腳本就中止，不會去猜。

### 驗證順序

```bash
# 1. 靜態檢查
orca vm recipe doctor ssh-host --json

# 2. 實機自我測試（不產生費用）：執行 create 並驗證回傳的 JSON
orca vm recipe doctor ssh-host --provision --json

# 3. 在機器上、repo 目錄裡
orca-ide vm env doctor --run-setup --json
```

SSH 模式下機器上沒有 Orca 的指令。第 3 步要用的 `orca-ide` 來自 Orca server 的 Linux 壓縮檔（`orca-server-linux-<x64|arm64>.tar.gz`，版本與 checksum 見 `vercel-lib.sh` 的 pin），解到暫存目錄執行 `bin/orca-ide`，跑完可以刪掉。

### `ssh-create.sh` 做了什麼

1. 用 `BatchMode=yes`（不會停下來問密碼）連進機器。
2. `projectRoot` 不存在就 clone；存在但不是 git checkout 且非空就中止，不動它。
3. 既有的 checkout 只做快轉（`git merge --ff-only`），而且只在它乾淨、目前分支就是 `repoRef` 時才做。有未提交變更、停在別的分支或 detached HEAD、本地有 origin 沒有的 commit，這幾種情況都**完全不動**，只在 stderr 說明原因，`create` 仍然成功。機器是共用的，腳本不重設、不切換別人的工作。
4. 機器上缺 `node`、`python3`、`gh`、`skillshare`、`claude` 時只在 stderr 警告；缺 `git` 則中止。
5. stdout 只印一個 JSON：`connection.type` 為 `ssh` 的連線資訊。

### 待確認（第一次接上真的 VM 時核對）

- Orca 透過 SSH 建立 workspace（worktree）、休眠、喚醒、刪除的實際行為。`--provision` 只驗證腳本印出的內容。
- 多個 workspace 同時使用同一台機器時的資源與互相影響。兩個 workspace 同時建立時，兩次 `ssh-create.sh` 會在同一個 checkout 上同時 `git fetch`，可能撞到 git 的 lock 而讓其中一次失敗；沒有加鎖，重試即可。
- 遠端指令假設登入 shell 接受 `VAR=值 指令` 的寫法（bash、zsh、dash、fish 3.1 以上）；只在 bash 上實測過。
- `jumpHost`、`proxyCommand` 兩條路徑只驗過「同時設定會中止」，沒有實際經過跳板連線。
- Windows：未測試。

### 疑難排解

| 現象 | 處理 |
| -- | -- |
| `missing in …/ssh-state.json: host username projectRoot` | 建立 state 檔並填這三欄 |
| `Host key verification failed` | 依「一次性準備」第 2 步把 host key 記進 `known_hosts`；若機器重灌過，先確認指紋再 `ssh-keygen -R <host>` |
| `Permission denied (publickey)` | 金鑰沒裝到機器上，或要在 state 指定 `identityFile`；Orca 啟動腳本時要讀得到 `SSH_AUTH_SOCK` |
| clone 失敗、`could not read Username` | 機器上還沒 `gh auth login` 與 `gh auth setup-git` |
| `warning: <tool> is not installed on the host` | 依「一次性準備」第 3 步安裝 |
| 機器上 `claude: command not found`，但 `ssh … 'bash -lc "command -v claude"'` 找得到 | 那個終端機是在 `~/.local/bin` 建立之前登入的；`source ~/.profile` 或重新登入 |

## Ubuntu 測試主機

先照[測試位置與隔離流程](../../testing/elf-unit/references/local-sandbox.md)核對專案、工作區與授權。只在指定的 Ubuntu 測試主機、以實際跑測試的**非 root 帳號**操作。適用於獲准的配對伺服器或 Orca 管理的 SSH 工作區。不要對一般部署機、其他人的共用主機或 Vercel 快照執行安裝。遠端不可用就回報，不回退開發機。

### 先檢查，再分別授權

從目標工作區 repo 根目錄執行。每次只選一種動作。不要對整支腳本使用 sudo。

```bash
bootstrap=scripts/orca-vm/remote/ubuntu-test-host.sh
bash "$bootstrap" --check
```

- 預設檢查 Ubuntu 24.04 以上、amd64 或 arm64、`/dev/kvm` 字元裝置、kvm 群組與目前 session 讀寫權、Docker Engine 版本與 systemd 服務、Compose 外掛、獨立 `sbx`、登入及網路政策。失敗回傳非零，按提示處理後重跑。缺 KVM 時由機器擁有者處理硬體或巢狀虛擬化，腳本不載入核心模組、不修改裝置模式。
- Docker Sandboxes 本身不需要主機 Docker Engine。這裡另檢查團隊測試主機的 Docker Engine 和 Compose。檢查不要求主機 Docker socket 權限，也不證明帳號能操作主機 daemon。整合測試仍要在沙盒內檢查獨立引擎。
- **只在獲准變更系統套件後**，由管理者確認已依 [Docker 官方 Ubuntu apt 指南](https://docs.docker.com/engine/install/ubuntu/#install-using-the-apt-repository)配置簽章金鑰與套件源，必要時自行執行 `sudo apt-get update`。再於互動終端執行 `bash "$bootstrap" --install`。只補缺少的官方套件（Engine、CLI、containerd.io、Buildx、Compose 外掛、`docker-sbx`）。已有整套 Engine 與外掛時只補缺少的 `docker-sbx`。先審閱模擬清單，確認後在互動終端輸入 `yes`。若後續 apt 提示非預期異動就拒絕。缺官方來源、套件衝突或模擬需移除、升級時停止，由管理者處理。不寫入 apt 來源或 daemon 設定。套件安裝本身可能啟動系統服務。
- **只在另獲准授予 KVM 權限後**執行 `bash "$bootstrap" --grant-kvm`，僅將目前帳號附加到 `kvm`，不加入 `docker`、不取代其他群組。完整登出再登入，重建仍沿用舊群組的 Orca 連線或終端。用 `id -nG` 和 `test -r /dev/kvm && test -w /dev/kvm` 確認。群組已生效可跳過這步。sudo 提示由操作者直接處理，禁止透過參數、管線、聊天或紀錄傳密碼。

### 登入與驗證

1. 舊 Orca 終端若已取得群組成員資格，可用 `sg kvm -c 'test -r /dev/kvm && test -w /dev/kvm'` 驗證，再以 `sg kvm -c 'bash scripts/orca-vm/remote/ubuntu-test-host.sh --check'` 單次執行。這不會更新父行程。各命令分開執行並立即記錄退出碼，不經 `head` 等管線。在新登入的工作區重新設定上述 `bootstrap` 變數。執行 `sbx --no-input ls -q`。只有出現 `not signed in to Docker` 時才由該使用者親自執行 `sbx login` 並完成瀏覽器授權，不分享登入連結、驗證碼或權杖。詳見 [Docker Sandboxes 安裝文件](https://docs.docker.com/ai/sandboxes/install/)。
2. 用 `sbx --no-input policy ls` 確認網路政策。只有明確顯示尚未初始化，且環境擁有者已核准時，才由擁有者依 `sbx policy init --help` 選擇政策，例如 `sbx --no-input policy init balanced`。這是全域變更，已有政策不得重設。其他錯誤停止並回報。
3. 重跑 `bash "$bootstrap" --check`。依共用流程確認沒有個人授權或正式服務憑證可供測試使用。獲准建立拋棄式本機沙盒後，執行 `bash "$bootstrap" --smoke`。它會重驗環境、建立無掛載的 shell 沙盒，檢查成功命令及預期退出碼 7，只移除這次建立成功的名稱，再核對名稱消失。兩個案例均符合預期且清理成功才回傳 0。若中斷、清理失敗或建立結果不明，先核對擁有權與殘留名稱，不可清空全部沙盒。
4. 留下去敏指令、退出碼和清理證據。這項驗證不含應用測試。測試主機上的登入或政策不會從開發機複製過來。

### 腳本回歸測試

在選定主機已可用的 Linux sbx 內，只需同層的 [ubuntu-test-host.sh](remote/ubuntu-test-host.sh) 和 [ubuntu-test-host.test.sh](remote/ubuntu-test-host.test.sh)。在該目錄執行 `bash ubuntu-test-host.test.sh`。測試使用 Bash 函式模擬系統與 Docker 指令，不需 sudo、帳密或內層 Docker 服務。涵蓋已安裝重跑、僅缺 sbx、來源與套件衝突、群組權限、過期 session、未登入、政策缺失、退出碼、同名建立失敗及清理失敗。
