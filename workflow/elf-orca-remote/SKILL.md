---
name: elf-orca-remote
description: Elf Express 的 Orca 遠端測試主機部署規範，當任務涉及準備 Ubuntu 遠端伺服器、安裝 docker-sbx、設定 KVM 權限或驗證 Orca 工作區的 Docker Sandboxes 時觸發。
metadata:
  version: 1.0.0
  owner: Elf Express
---

# Orca 遠端伺服器部署與 Ubuntu 測試主機驗證

## 1. 何時使用

為已指定的 Orca 專案遠端準備測試環境，或排查「已連線但無法啟動沙盒」。一般測試走 `testing__elf-unit` 的 [測試位置與隔離流程](../../testing/elf-unit/references/local-sandbox.md)。只需要執行測試時，沒有安裝、變更群組或初始化政策的授權。

- [Orca 部署入口](../../scripts/orca-vm/README.md) 與 [orca.yaml](../../orca.yaml) 記錄兩種 recipe。Vercel 由 [base-install.sh](../../scripts/orca-vm/remote/base-install.sh) 準備映像、[start-serve.sh](../../scripts/orca-vm/remote/start-serve.sh) 啟動 Orca server。共用 SSH 主機由 [ssh-create.sh](../../scripts/orca-vm/ssh-create.sh) 準備 repo，無須在該機啟動 Orca server。兩者都不自動設定測試主機。
- [Ubuntu bootstrap](../../scripts/orca-vm/remote/ubuntu-test-host.sh) 只處理測試工具。以下路徑相對於 `elf-express/skillshare-source` 已核對版本的 repo 根目錄。同步後只有 skill 時，切到團隊來源 checkout，以 `git remote get-url origin` 在終端核對 repo（不要回傳可能含憑證的 URL），再用 `git rev-parse HEAD` 比對已審核的 SHA、`git status --short -- scripts/orca-vm/remote/ubuntu-test-host.sh` 確認沒有本地修改。若遠端沒有此 checkout，可由已核對的來源以 `git show HEAD:scripts/orca-vm/remote/ubuntu-test-host.sh` 匯出單檔，經專案核准的檔案傳輸方式送至遠端私有暫存目錄，兩端核對 SHA-256 後以該檔絕對路徑取代下列腳本路徑。不傳整個 repo 或憑證。

## 2. 固定規則

1. **MUST** 先依專案設定與授權確認工作區、執行端及非 root 帳號。已在遠端就留在該處，配對端也可能回報 `local`。單有 SSH 目標或 recipe 不能證明是該專案的測試機，選錯可能改到共用服務。
2. **MUST** 分開確認套件變更、KVM 權限及首次全域政策的授權。**MUST NOT** 整支腳本用 sudo、加入 `docker` 群組、改裝置模式、重設既有政策或將憑證放入腳本。這些變更可能影響其他使用者或擴大主機權限。
3. **MUST** 每條命令單獨記錄退出碼，失敗先排查。**MUST NOT** 用 `| head` 判定成功，管線尾端可能遮蔽前面的錯誤。登入成功不代表網路政策已初始化。
4. **MUST** 在選定主機使用獨立的本機 sbx，失敗不得改跑普通容器、開發機或雲端。Docker Engine 和 Compose 都無法證明 KVM 與沙盒隔離可用。

## 3. 標準範本

### 3.1 核對環境與安裝來源

在指定遠端工作區的互動 Bash 終端，先核對 `id -un`、`id -u`（不得是 0）、`/etc/os-release`、`dpkg --print-architecture` 和 `test -c /dev/kvm`。以 [Docker Linux 安裝條件](https://docs.docker.com/ai/sandboxes/install/) 為準。主機需支援 KVM，虛擬機另需巢狀虛擬化。

```bash
bootstrap=scripts/orca-vm/remote/ubuntu-test-host.sh
bash "$bootstrap" --check
rc=$?
printf 'check exit=%s\n' "$rc"
```

若缺套件，執行 `apt-cache policy docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin docker-sbx`。核對候選版本來自 `https://download.docker.com/linux/ubuntu`，無候選版本或來源有疑義先停。由獲准管理者依 [Docker 官方 apt 指南](https://docs.docker.com/engine/install/ubuntu/#install-using-the-apt-repository) 核對簽章金鑰和來源，必要時更新索引。不要覆寫現有設定。

- 只缺獨立 CLI 時先跑 `apt-get -s --no-remove install docker-sbx`，核對只新增預期套件。Engine 和 Compose 是團隊主機工具，sbx 本身可獨立安裝。
- 套件變更獲准後執行 `bash "$bootstrap" --install`。只補缺少項目。審閱模擬結果，核准才由操作者在終端輸入 `yes`，親自處理 sudo。衝突、移除或升級計畫交由管理者處理。
- 分別驗證 `dockerd --version`、`systemctl is-active docker.service`、`docker compose version`、`sbx version`。這些檢查不需開放主機 Docker socket。

### 3.2 KVM 與舊 Orca 終端

先用 `target=$(id -un)` 確認目前就是指定非 root 測試帳號。比較 `id -nG "$target"` 和 `id -nG`，前者查帳號，後者查目前 session。

- 缺群組成員資格且已另獲授權時才執行 `bash "$bootstrap" --grant-kvm`，等效於缺少時執行 `sudo usermod -aG kvm "$target"`。保留原群組。若不存在 `kvm` 群組或裝置，先請管理者檢查主機。
- 完整登出後重新登入，重開 Orca 連線與終端。執行 `test -r /dev/kvm && test -w /dev/kvm`，須回傳 0。新工作階段要重新設定 `bootstrap`。
- 帳號已在群組、舊 Orca session 尚未生效時，可逐條使用以下命令。只影響子行程。若要求群組密碼就停止，不嘗試取得密碼。

```bash
sg kvm -c 'test -r /dev/kvm && test -w /dev/kvm'
sg kvm -c 'sbx --no-input ls -q'
sg kvm -c 'sbx --no-input policy ls'
```

### 3.3 登入、政策與隔離驗證

1. 以目標帳號執行 `sbx --no-input ls -q`。若顯示 `not signed in to Docker`，由本人在該主機執行 `sbx login` 並完成授權，再查一次。不要使用 sudo、轉送開發機 token 或記錄登入連結。
2. 單獨執行 `sbx --no-input policy ls`。成功則檢視並保留原政策。只有明確顯示 `global network policy has not been initialized`，且環境擁有者核准首次採用 balanced，才由擁有者執行 `sbx --no-input policy init balanced`，接著重查。其他失敗不得推定為尚未初始化。
3. 依共用流程核對全域秘密範圍與政策，確定不會帶入正式或個人授權。執行 `bash "$bootstrap" --check` 通過後，獲准建立暫存沙盒才執行 `bash "$bootstrap" --smoke`。舊終端用 `sg kvm -c 'bash scripts/orca-vm/remote/ubuntu-test-host.sh --smoke'`。不傳入 repo、家目錄、金鑰或主機 socket。
4. 腳本建立唯一名稱的無掛載 shell，驗證成功命令回傳 0、預期失敗回傳 7。退出時只對本次建立成功的名稱執行 `sbx --no-input rm --force "$owned"`，再以 `sbx --no-input ls -q` 精確比對該名稱已消失。建立結果不明時只記錄候選名稱，先確認歸屬。清理失敗須另記，不能遮蔽原失敗。
5. 留存去敏後的執行位置、指令、版本、退出碼、通過／失敗／跳過數及清理證據。冒煙驗證只證明環境可用。應用測試須另依對應測試 skill 執行。

## 4. 禁止簡化

- 不因已有 Docker 就省略 `docker-sbx`、KVM、登入和政策檢查。
- 不把安裝或授權命令塞進 workspace 自動 setup、共用 SSH recipe 或 Vercel 映像。
- 不以 `prune`、`reset`、批次刪除或清空他人沙盒解決失敗。

## 5. 檢查清單

- [ ] 已核對專案、目標帳號、測試用途與各項授權。
- [ ] apt 來源與套件已核對，當前程序可讀寫 KVM，登入與政策查詢各自成功。
- [ ] 成功、預期失敗和清理均有獨立證據，未記錄帳密。

## 6. 常見錯誤

| 現象 | 處理 |
|---|---|
| 帳號有 kvm，終端仍無權限 | 比對兩種 `id -nG`，重新登入或使用上述 `sg`，仍失敗就查裝置與虛擬化 |
| `ls` 成功，`policy ls` 失敗 | 讀取原始錯誤，依 §3.3 區分首次初始化、權限或連線問題 |
| 套件已安裝但 CLI 或服務不可用 | 核對 PATH、systemd 狀態與帳號，勿重裝、提權或回退 |
| 腳本模擬通過但真機不通 | [模擬測試](../../scripts/orca-vm/remote/ubuntu-test-host.test.sh) 不連真實 daemon，仍需在目標帳號下驗證 |

## 7. 待確認

- 其他 Ubuntu 架構、巢狀虛擬化及客製鏡像須逐環境實測，不能沿用另一台機器的通過紀錄。
