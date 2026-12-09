---
name: elf-stack
description: |
  Elf Express 技術堆疊版本的唯一真實來源（single source of truth），規定每個工具的版本、在 repo 中的釘選方式，以及既有專案要升級還是登記例外；不涵蓋大版本的寫法遷移（歸各領域 skill）。
  當任務涉及建立新專案、新增或升級套件 / SDK / runtime、撰寫 global.json、.nvmrc、package.json 的 engines 或
  packageManager、Directory.Packages.props、docker image tag（完整 tag 或浮動 tag）、Cargo.toml 的 rust-version（MSRV）
  與 crate／Tauri plugin 版本、MSRV 或版本升級要誰核准、CI 的 setup-* 或任何 `uses:` 行、審查 Dependabot PR、
  審查 PR 時比對既有專案與團隊版本的差距、使用者要求「用最新版」、例外登記，或需要回答「團隊用哪一版」時觸發。
metadata:
  version: 2.1.0
  owner: Elf Express
---

# Elf Express 技術堆疊版本（elf-stack）

本 skill 是版本號的**唯一來源**。其他 skill（elf-dotnet、elf-sqlsugar、elf-postgresql、elf-vue、
elf-cicd-backend…）只引用這張表，不自行寫版本號。表上沒有的東西，AI **不得自行決定版本**。

版本依據：v1 依參考專案 `TypingTrainer`（2026-09）；v2 依 Linear E-426（2026-10-25 lint／TS 盤點，見 `references/lint-toolchain-audit.md`）與 Eddie 對 2026-10-29 盤點的裁定（Multica E-45 定案）。表中並列 v1 值，讓既有專案看得到自己在哪。
參考專案與團隊標準不一致的地方，在表中以「參考專案現況」註明。

單號寫法：單號前面寫來源（Linear E-426、Multica E-45），後面加幾個字說明它是什麼；新增單號時照做，只寫數字，下一個代理讀不懂。

## 0. 適用範圍：新 repo 用 v2，既有 repo 依自己的步調收斂

**新建立的 repository 照 v2 欄寫。** 遷移成本在第一天是零，之後只會增加，所以新 repo 開在 v1 值是缺陷，不是選項。新 repo 永遠不登記例外；v2 對某個新 repo 行不通時，那是 v2 的錯，要在本 skill 提出。

**既有 repository 預期收斂到 v2，但不強迫。** 有些升級風險是真的（Vite 6→8、Pinia 2→4、vue-router 4→5、.NET 測試工具鏈的 major）。既有 repo 在排好升級單之前維持現值，期間登記在 `references/exceptions.md`：專案、偏離項目、一行理由、收斂單（或明寫「none yet」）。沒列在例外清單的項目照 v2。

動 manifest 之前，先判斷是哪一種情況：

1. repo 登記在 `references/exceptions.md` → 只對列出的項目照例外走。
2. repo 還沒有任何 release → 全部用 v2。
3. 其他情況是沒登記的既有 repo → 新加的東西用 v2；已經釘在 v1 值的東西不動，回報差距（規則 1），並告訴 Eddie 這個專案需要開升級單或登記例外；不得默默升級。

## 1. 何時使用

- 建立新 repo / 新專案骨架，需要寫版本釘選檔。
- 新增套件、升級套件、升級 SDK / runtime / docker image。
- 撰寫 CI（`actions/setup-node`、`actions/setup-dotnet`、`dtolnay/rust-toolchain`、任何 `uses:`）的版本參數。
- 使用者或其他 skill 問「團隊用哪一版 X」。
- 審查 Dependabot PR。
- 比對既有專案與本表的差距（例如審查 PR 時順便看版本）。

## 2. 固定規則

1. **MUST** 以本表為準。其他文件、README、舊專案與本表衝突時，以本表為準，並回報衝突。其中，既有專案的版本低於本表是「差距」，不是違規：**MUST** 回報差距（項目、專案現值、本表值、是否跨 major、是否已登記在 `references/exceptions.md`）；**MUST NOT** 在與升級無關的變更裡順手修正；**MUST NOT** 以差距為由阻擋該變更合併。WHY：本表一次跨好幾個 major（Vite 6→8、Pinia 2→4、vue-router 4→5）時，照字面執行會讓每個舊專案瞬間全面違規，代理就會要求整批升級；列成差距，落後仍看得到，升級照 §0 與第 6 節另開單。
2. **MUST** 每個版本都用表中「釘選方式」寫進 repo，不可只寫在 README 或口頭約定。
3. **MUST NOT** 在沒有使用者明確要求的情況下升級任何版本（包含「順手」升級 patch）。建立新專案時寫入本表值不算升級。使用者說「用最新」時，「最新」指本表值，不是 registry latest；registry 有比本表新的版本時，列出來並建議先依第 6 節開 PR 改本表。WHY：registry latest 可能越過相容上限（例如 TS 7 對 typescript-eslint `<6.1.0`），本表值才是查證過的組合。
4. **MUST NOT** 使用表中標為「待確認」的值作為最終決定；遇到時照「暫定值」寫，並在 PR / 回覆中列出。
5. **MUST** .NET 套件版本集中在 `Directory.Packages.props`；`.csproj` 內的 `<PackageReference>` **不得**帶 `Version=`。
6. **MUST** 提交 lockfile（Node 專案 `pnpm-lock.yaml`、Rust／Tauri 專案 `Cargo.lock`），CI 以鎖定模式安裝（`pnpm install --frozen-lockfile`、`cargo build --locked`）。WHY：lockfile 被 git 忽略時，每個「解析版本」都只是本機快照，不是 repo 的事實。.NET 的 `packages.lock.json` 見第 8 節待確認。
7. **MUST NOT** 使用 `latest`、`*` 或浮動 docker tag。比該映像完整版本短的 tag（如 `mcr.microsoft.com/dotnet/sdk:10.0` 這類 `major.minor` 簡寫、`postgres:18`）與 `alpine`／`stable`／`mainline` 這類滾動別名（如 `nginx:alpine`）都算浮動；映像一律寫 3.1 容器映像表或 PostgreSQL 列的完整 tag。WHY：浮動 tag 每次 pull 可能拿到不同映像，同一份 Dockerfile 今天與下週建出來的不一樣；表上的 tag 有查證紀錄（`references/docker-images.md`）。既有專案的現值是浮動 tag 時，規則 1 的「是否跨 major」**MUST** 這樣比：`major.minor` 簡寫直接比 tag 上的 major；滾動別名比 `references/docker-images.md`「浮動別名查證日指向」記錄的完整 tag（例 `nginx:alpine` 指向 `1.31.8-alpine`，與表值同 major），並寫明比的是別名在查證日的指向、不是已部署映像的實際版本；**MUST NOT** 沒查過部署映像就說它是哪一版。WHY：滾動別名本身沒有版號，不給比較對象時只能答「無法判定」，規則 1 的五欄就缺一欄。
8. 升級流程見第 6 節：**先改本表，再改專案**。
9. **MUST** 範本與文件中的 `uses:` 一律釘 40 碼 commit SHA 並在行尾註解版本，SHA 與版本逐字取自 3.5 節對照表；升版先改本表再改範本。WHY：tag 可被改指；tj-actions/changed-files 於 2025-03 被改指 tag，外洩使用者 CI secrets（CVE-2025-30066，`gh api advisories/GHSA-mrrh-fwg8-r2c3`）；elf-cicd-desktop 的 release.yml 把自動更新簽章金鑰交給未釘的 action（Linear E-302 稽核）。證據見 `references/simplification-evidence.md` E1–E3。
10. **MUST NOT** 把 `uses:` 改回 `@vN`／`@stable`／分支名，或新增未列在 3.5 對照表的 action。WHY：同規則 9。
11. **MUST** 下游 repo 啟用 Dependabot 的 `package-ecosystem: github-actions` 更新。WHY：釘 SHA 後 action 的安全修補不會自動進來，沒有更新機制等於把舊版凍結。Dependabot 對 SHA 釘選發 PR 並同步更新同一行的版本註解（GitHub 官方文件已確認，連結見 `references/simplification-evidence.md`）。下游 `dependabot.yml` 的 `github-actions` 區塊 **MUST** 忽略主版本升級：`ignore: - dependency-name: "*"` 加 `update-types: ["version-update:semver-major"]`（寫法同 `mcp/elf-mcp-gateway` 的 `semver-major` ignore）。WHY：規則 3 禁止未經明確要求就升級，主版本升級要先改 3.5 對照表（見 6）再動專案，Dependabot 不該自行跨主版本。主版本升級不是永遠不做：要開單、規劃後再升，否則舊的主版本總有一天會停止提供安全修補。下游 repo 收到 Dependabot PR 就是通知：先更新 3.5 節，3.5 與該 PR 的 SHA／版本一致後才可合併；團隊不採用該版本就關閉 PR。
12. **MUST** 把 peer 範圍相容和產品驗收分開說。「A 的 peer 範圍包含 B 的版本」只表示這個組合被允許，不代表 repo 的 lint、typecheck、測試、build、E2E 會過；回報時寫明實際跑了哪幾項。WHY：peer 相容常被當成「已驗證」，結果升級到產品才壞。

## 3. 版本表

range 寫法：npm range 除註明外一律用 caret（`^`）；NuGet 套件、`packageManager`、`global.json`、docker tag 與 action SHA 寫精確值；**本表列出的** Cargo crate 也寫精確 `major.minor.patch`，與 NuGet 同待遇。未列在本表的 Cargo 相依（例 `serde`、`serde_json`）沿用既有 range 寫法，由規則 6 的 `Cargo.lock` ＋ `--locked` 鎖定，是否納表見第 8 節。把表列 Cargo crate 或 3.7 Tauri 批次的值寫進 manifest 時，回覆要說明它們屬 Tauri 批次、各自是精確值還是 npm caret 預設（WHY：同一批 Cargo 寫精確值、npm 寫 caret，不說明，讀者會把其中一邊改成另一邊的寫法）。「v1」是前一版表（1.1.0）的值，「v2」是本表現行值。「待確認」指沒有裁定的項目，沿用 v1。

### 3.1 Runtime / SDK / 基礎設施

| 項目 | v1 | **v2** | 釘選方式 | 備註 |
|------|----|--------|----------|------|
| Node.js | 24.18 | **24.22.2**（24 線） | `.nvmrc`（內容 `24.22.2`）＋ `package.json` `"engines": { "node": ">=24.22.2" }` ＋ `pnpm-workspace.yaml` `engineStrict: true` | Node 26 LTS 是 major，要團隊決議並附遷移計畫（第 6 節）；`@types/node` 跟著 Node 維持 24 線。參考專案用 npm，以 `.npmrc` `engine-strict=true` 達成；新專案改由 `pnpm-workspace.yaml` 設定，`.npmrc` 只放 registry / auth |
| pnpm | 11.x（暫定） | **12.16.1** | `package.json` `"packageManager": "pnpm@12.16.1"`（完整版號）；CI 用 `pnpm/action-setup`（不寫 `version:`，讀 `packageManager`）；Docker 用 `npm install -g pnpm@${PNPM_VERSION}`（值為 `12.16.1`）。**不使用 corepack** | 已決定 12 線。v4.4.0 的 `pnpm/action-setup`（3.5）能否讀 pnpm 12 的 `packageManager` 尚未查到證據，見第 8 節；第一個新 repo 的 CI 要實際確認。參考專案仍用 npm（`package-lock.json`）；新專案用 pnpm |
| .NET SDK | 10.0（feature band 未定） | **10.0.403** | repo 根目錄 `global.json`：`"version": "10.0.403"`, `"rollForward": "latestFeature"` | 最低 feature band 改為 4xx。CI 以 `global-json-file: global.json` 讀取 |
| .NET TFM | net10.0 | **net10.0** | `server/Directory.Build.props` 的 `<TargetFramework>net10.0</TargetFramework>` | 參考專案寫在每個 csproj；新專案集中 |
| ASP.NET Core 套件 | 10.0.12 | **10.0.14** | `Directory.Packages.props`（`Microsoft.AspNetCore.OpenApi` 等） | 與 `Microsoft.AspNetCore.Mvc.Testing`（3.3）同批、同版 |
| PostgreSQL | 18 | **18.6** | docker image `postgres:18.6`（compose 與 Testcontainers 用相同 tag） | 釘到 minor；OS 變體（`-bookworm`／`-alpine`）待確認（第 8 節）。參考專案用 SQLite；團隊標準改 PostgreSQL，見 elf-postgresql |
| SqlSugarCore | 5.1.4.221 | **5.1.4.221** | `Directory.Packages.props` `<PackageVersion Include="SqlSugarCore" Version="5.1.4.221" />` | 確切 minor 待確認（第 8 節）；見 elf-sqlsugar |
| Npgsql | 由 SqlSugarCore 5.1.4.221 間接帶入 5.0.18 | **間接 5.0.18** | 不直接引用；`Directory.Packages.props` 不寫 Npgsql | 方向是 10.0.3。SqlSugarCore 5.1.4.221 的 `PostgreSQLProvider` 預設開啟 `Npgsql.EnableLegacyTimestampBehavior`（`StaticConfig.AppContext_ConvertInfinityDateTime = true` 時不開），Npgsql 10.0.3 仍讀這個開關，但還沒在團隊專案實跑；由 Multica E-47（Npgsql 10.0.3 `timestamptz` 驗證）驗過才改成顯式引用。新 repo 用間接 5.0.18 就是本表值，不算例外。見 elf-postgresql 的時間欄位說明 |
| Rust | stable | **stable ＋ `rust-toolchain.toml`** | `rust-toolchain.toml`（`channel = "stable"`、`components = ["rustfmt", "clippy"]`）；`Cargo.toml` `rust-version = "1.90"`（MSRV，依 `tauri`／`tauri-build` 在 crates.io 宣告的 `rust_version`；升 MSRV 比照 minor，見第 6 節）、`edition = "2021"`；CI `dtolnay/rust-toolchain`（SHA 見 3.5） | 新 repo 附 toolchain 檔（v1 對此待確認）。參考專案無 `rust-toolchain.toml` |
| OpenSpec CLI | 表未列 | **2.3.0** | npm 套件 `@fission-ai/openspec`，釘完整版本 | 依 `_openspec/package.json` 版號，並核對 npm 已發布。供 SuperSpec 的 OpenSpec 規格層使用 |

**容器映像**（`docker/*.Dockerfile` 的 `FROM`；查證紀錄見 `references/docker-images.md`；規則 7）

| 映像 | v1 | **v2** | 釘選方式 | 備註 |
|---|---|---|---|---|
| Node（web 建置） | 表未列 | **`node:24.22.2-alpine`** | `docker/web.Dockerfile` 建置階段 `FROM` | 與 Node.js 列同版，屬 Node 批次 |
| nginx（web 執行） | 表未列（範本 `nginx:alpine`） | **`nginx:1.31.8-alpine`** | `docker/web.Dockerfile` 執行階段 `FROM` | mainline 線（`nginx:alpine` 所指的線）；改用 stable 線是版本決定，走第 6 節 |
| .NET SDK 映像 | 表未列（範本 `10.0`） | **`mcr.microsoft.com/dotnet/sdk:10.0.403`** | `docker/api.Dockerfile` 建置階段 `FROM` | 與 .NET SDK 列（`global.json`）同值 |
| ASP.NET Core 執行映像 | 表未列（範本 `10.0`） | **`mcr.microsoft.com/dotnet/aspnet:10.0.14`** | `docker/api.Dockerfile` 執行階段 `FROM` | 與 ASP.NET Core 套件列同值，屬 ASP.NET 批次；MCR 沒有 `aspnet:10.0.403` |

### 3.2 前端 / 桌面（v1 取自參考專案 `apps/package.json`、`src-tauri/Cargo.toml`）

| 項目 | v1 | **v2** | 批次 | 釘選方式／備註 |
|------|----|--------|------|----------------|
| Vue | `^3.5.13` | **`^3.5.44`** | — | `package.json` dependencies ＋ lockfile（v1 參考專案解析 3.5.43） |
| Vite | `^6.4.3` | **`^8.3.5`** | Vite | devDependencies ＋ lockfile。比 v1 跨兩個 major；既有 repo 照 §0 登記例外或開升級單，遷移要團隊決議 |
| @vitejs/plugin-vue | `^6.0.9` | **`^6.0.10`** | Vite | devDependencies；不與 Vite 分開升 |
| TypeScript | `^6.0.3` | **`^6.0.3`** | TS | devDependencies ＋ lockfile；受 typescript-eslint `<6.1.0` 限制（3.6）。Eddie 指定方向是 `^7.0.2`；3.6 上限解除前維持 `^6.0.3`，由 Multica E-48（TypeScript 7 解除條件追蹤）追蹤。新 repo 用 `^6.0.3` 就是本表值，不算例外 |
| vue-tsc | `^3.3.13` | **`^3.3.13`** | TS | devDependencies ＋ lockfile；BasicApp 例外見 `references/exceptions.md`；TS 上限解除時重新確認 |
| Pinia | `^2.2.6` | **`^4.1.0`** | Router | dependencies；與 vue-router 同一張單 |
| vue-router | `^4.4.5` | **`^5.4.0`** | Router | dependencies |
| vue-i18n | `^11.4.16` | **`^11.4.16`** | — | dependencies。BasicApp 已依安全性修補升級（Multica E-21 升級、Multica E-22 補登） |
| Vitest | `^5.0.1` | **`5.0.5`**（精確） | — | devDependencies；**註明例外**：不套用 §3 前言的 caret 預設，與 `@vitest/coverage-v8` 寫完全相同的精確版號（elf-cicd-frontend 規則 16、elf-unit）；V8 覆蓋率門檻由 elf-cicd-frontend 擁有 |
| @vitest/coverage-v8 | — | **`5.0.5`**（精確） | — | `apps/package.json` devDependencies；**註明例外**：不套用 §3 前言的 caret 預設，版號必須與 Vitest 列完全相同、不帶 `^`，兩者一起升；寫進 manifest 或回答版號時要說明這是 caret 預設的註明例外（WHY：不說明，讀者會以為漏寫 `^` 而改回 caret，兩個套件就各自浮動） |
| @playwright/test | `^1.63.0` | **`^1.64.1`** | — | 根 `package.json` devDependencies |
| eslint-plugin-vue | `^10.11.1` | **`^10.12.0`** | Lint | 根 `package.json` devDependencies ＋ lockfile；與 3.6 同值 |
| globals | `^17.13.0` | **`^17.13.0`** | Lint | 根 `package.json` devDependencies ＋ lockfile |
| Tauri CLI（@tauri-apps/cli） | `^2.11.4` | **`^2.12.4`** | Tauri | 根 `package.json` devDependencies |
| @tauri-apps/api | `^2.11.1` | **`^2.12.4`** | Tauri | dependencies |
| tauri（Rust crate） | `"2"` | **`"2.12.5"`** | Tauri | `src-tauri/Cargo.toml` ＋ commit `Cargo.lock` |
| tauri-build | `"2"` | **`"2.7.4"`** | Tauri | `[build-dependencies]` |
| tauri-plugin-updater（Rust crate） | `"2"` | **`"2.14.1"`** | Tauri | `src-tauri/Cargo.toml` 桌面 target dependencies，精確值 ＋ commit `Cargo.lock` |
| tauri-plugin-process（Rust crate） | `"2"` | **`"2.4.0"`** | Tauri | 同上 |
| @tauri-apps/plugin-updater | 範本未寫 | **`^2.14.1`** | Tauri | `apps/package.json` dependencies，npm caret 預設（不是例外） |
| @tauri-apps/plugin-process | 範本未寫 | **`^2.4.0`** | Tauri | 同上 |
| ant-design-vue | `^4.2.6` | **`^4.2.6`** | — | dependencies（`apps/package.json`） |

> UI 元件庫（已決議）：**ant-design-vue 4** 是團隊標準。既有 SoybeanAdmin / NaiveUI repo 屬歷史例外，依該 repo 自己的 CLAUDE.md；AI 不得在任何 repo 自行替換 UI 庫。

> eslint-plugin-vue 10 與 globals（Linear E-415 補入，取自 ELF.Studio v0.1.1）：v10 的 flat config 不再提供 v9 給的 browser globals，也不再把 `globals` 列為自己的相依，所以用 v10 的 repo 必須自己裝 `globals` 並在 `eslint.config.js` 供應（`.vue` 用 `globals.browser`、Node 腳本用 `globals.node`）；`.ts` 不受影響，typescript-eslint 的 `eslint-recommended` 對 TS 檔關掉 `no-undef`。v10 另宣告 `postcss-selector-parser: ^7.1.4`，這是 ELF.Studio 升到 v10 的原因（6.x 線沒有 GHSA-rj75-hqrm-r3gf 的修補版）。
> 上段是直接組裝設定時的責任；採 3.6 的 antfu 組合時，`globals`、Vue plugin 與 parser 由 preset 帶入。設定檔若自行 import 套件，仍須直接宣告相依，不能依賴 pnpm 未公開的間接相依。

### 3.3 .NET 測試（團隊已決議：`server/tests/<Project>.Tests/`、整合測試 `server/tests/<App>.Api.IntegrationTests/`、xUnit、`coverlet.msbuild`、合併後 line 55% 強制 / branch 50% 建議）

| 套件 | v1 | **v2** | 批次 | 釘選方式 |
|------|----|--------|------|----------|
| xunit | 2.9.3 | **2.9.3** | — | `Directory.Packages.props` |
| xunit.runner.visualstudio | 3.1.4 | **4.0.1** | .NET 測試 | `Directory.Packages.props`；major，與同批另兩個 major 共用一張「測試工具鏈遷移」單 |
| Microsoft.NET.Test.Sdk | 17.14.1 | **18.11.0** | .NET 測試 | `Directory.Packages.props`；major，升級後重新確認 CI 覆蓋率門檻寫法仍有效 |
| coverlet.msbuild | 6.0.4 | **10.1.0** | .NET 測試 | `Directory.Packages.props`（**不用** `coverlet.collector` / `--collect:"XPlat Code Coverage"`）；major，升級後重跑下方門檻指令 |
| Microsoft.AspNetCore.Mvc.Testing | 10.0.12 | **10.0.14** | ASP.NET | `Directory.Packages.props`（與 ASP.NET Core 套件同版） |
| Testcontainers.PostgreSql | 4.15.0 | **4.16.0** | — | `Directory.Packages.props`（整合測試用，見 elf-integration） |

覆蓋率指令（門檻看**所有測試專案合併後**的總覆蓋率，不要求每個測試專案單獨達 55%；多個測試專案時的報告合併寫法由 elf-cicd-backend 擁有）：

```bash
dotnet test server/<App>.slnx -c Release \
  -p:CollectCoverage=true -p:Threshold=55 -p:ThresholdType=line -p:ThresholdStat=total
```

### 3.4 MCP server（Node / TypeScript，elf-mcp-server 範本）

| 項目 | v1 | **v2** | lockfile 實際解析 | 釘選方式 |
|------|----|--------|-------------------|----------|
| express-rate-limit | `^8.7.1` | **`^8.7.1`** | 8.7.1 | `elf-mcp-server` 範本 `templates/package.json` dependencies ＋ lockfile |

### 3.5 GitHub Actions 釘選（commit SHA）

`uses:` 一律寫 40 碼 commit SHA，行尾以 `# <版本>` 註解版本；SHA 與版本以本表為準（規則 9–11）。SHA 取得方式：`gh api repos/<owner>/<repo>/commits/<版本> --jq .sha`（取 commit，不取 annotated tag 物件）。

這張表沒有 v2 裁定，維持 v1 SHA；各 major 各自開單，Dependabot 的 patch／minor PR 要等本表改成同一 SHA 才合併。「2026-10-29 最新」欄取自 Eddie 的盤點，只供規劃，不是核准的版本。

| Action | 版本 | Commit SHA | 2026-10-29 最新 | 備註 |
|--------|------|------------|-----------------|------|
| `actions/checkout` | v5.1.0 | `fbc6f3992d24b796d5a048ff273f7fcc4a7b6c09` | v7.0.1 | major → 開單 |
| `actions/setup-dotnet` | v5.4.0 | `26b0ec14cb23fa6904739307f278c14f94c95bf1` | v6.0.0 | major → 開單 |
| `actions/setup-node` | v5.0.0 | `a0853c24544627f65ddf259abe73b1d18a591444` | v7.1.0 | major → 開單；與 Node 批次一起動 |
| `actions/upload-artifact` | v5.0.0 | `330a01c490aca151604b8cf639adc76d48f6c5d4` | v7.0.2 | major → 開單 |
| `actions/download-artifact` | v5.0.0 | `634f93cb2916e3fdff6788551b99b062d0335ce0` | v8.0.2 | 只出現在 elf-allure-report 的說明文字（沒有 `uses:` 行），validate.sh 對它報「未使用」警告是預期的 |
| `anthropics/claude-code-action` | v1.0.252 | `f27be6b65a4652f08a2ba3cff79114829b588967` | v1.0.264 | patch：先更新本列，再接受 Dependabot PR |
| `docker/build-push-action` | v7.4.0 | `c3c9e263c25d99ce0380d002d59b67737d91b0dc` | v7.4.0 | docker 批次（Multica E-143 升到 Node 24 版） |
| `docker/login-action` | v4.8.0 | `8aa5831fb8d48d8f76594c7ddde61ae58019f550` | v4.7.0 | docker 批次（Multica E-143 升到 Node 24 版） |
| `docker/setup-buildx-action` | v4.4.1 | `f87e5991a6d7451dcb8d9637bfbc97413f497069` | v4.4.1 | docker 批次（Multica E-143 升到 Node 24 版） |
| `pnpm/action-setup` | v4.4.0 | `fc06bc1257f339d1d5d8b3a19a8cae5388b55320` | v6.1.0 | major → 開單 |
| `Swatinem/rust-cache` | v2.9.2 | `6323deb102c322ba6fcbdcafc7e3dddab59af2b6` | v2.9.3 | patch：先更新本列，再接受 Dependabot PR |
| `tauri-apps/tauri-action` | v0.6.2 | `84b9d35b5fc46c1e45415bdb6144030364f7ebc5` | action-v1.0.0 | major → 開單；重跑 elf-cicd-desktop 三平台矩陣 |
| `dtolnay/rust-toolchain` | master@2026-10-16 | `683b588c487a69d01f6c6ddf40f036ff682cc2c8` | master HEAD | 需人工更新：釘的是分支 commit，Dependabot 可能只把 SHA 升到最新 commit 而不更新 `master@<日期>` 註解（證據 E4），日期與 SHA 要人工核對 |

### 3.6 lint／format 工具鏈（Linear E-426 lint／format／TS 盤點，2026-10-25）

**目標是完整採用 `@antfu/eslint-config`**，由 ESLint／preset 管理 JS／TS／Vue、JSON／JSONC、YAML／TOML 等，CSS／HTML／Markdown 等依需要啟用 `formatters`，逐副檔名驗證覆蓋；不是只加 `eslint-plugin-format`。新版本取查證當日最新穩定版，不採 beta／RC；TS 與 Node 型別的相容例外見下方。表列值是**目標版本**，不是兩個產品已安裝或已通過 CI 的宣告。除 eslint-plugin-vue 與 3.2 一致改為 `^10.12.0` 外，其餘沿用 v1，整張表同批（Lint）移動。

| 套件 | 版本（range） | 釘選方式／適用範圍 |
|------|---------------|-------------------|
| eslint | `^10.13.0` | 工具鏈所在 workspace 的 devDependencies ＋ lockfile |
| @antfu/eslint-config | `^10.0.0` | devDependencies ＋ lockfile；完整 preset |
| eslint-plugin-format | `^2.0.1` | devDependencies ＋ lockfile；啟用外部 formatters 時直接安裝的 optional peer |
| typescript-eslint | `^8.72.0` | 手動組裝設定才直接裝；antfu 透過 `@typescript-eslint/parser`／`eslint-plugin` 的 `^8.72.0` 帶入，不重疊啟用兩套 recommended |
| eslint-plugin-vue | `^10.12.0` | antfu 間接帶入並由 lockfile 固定；自行 import 時直接宣告（同 3.2） |
| vue-eslint-parser | `^10.4.1` | antfu 間接帶入並由 lockfile 固定；自行 import 時直接宣告 |
| globals | `^17.13.0` | antfu 間接帶入並由 lockfile 固定；自行 import 時直接宣告（同 3.2） |
| @types/node | `^24.19.2` | devDependencies ＋ lockfile；跟隨 3.1 的 Node 24，不採最新主版 26 的 API 型別 |
| @eslint/js | `^10.0.1` | 手動組裝 JS recommended 才直接裝；完整 antfu 目標不額外疊加 |
| prettier | `^3.9.10` | 過渡期獨立 CLI 才直接裝；完整 antfu 目標不另跑 CLI，plugin 內部使用 formatter 不等於另一套 CLI |
| eslint-config-prettier | `^10.1.8` | 過渡期手動 ESLint＋Prettier 組合使用；遷到完整 antfu 後移除 |

pnpm catalog 專案把 range 集中在 `pnpm-workspace.yaml`，使用端寫 `catalog:`；非 catalog 專案寫 `package.json`，都必須提交 lockfile。BasicApp 目前忽略 lockfile 是待 E-428 修正的 repo 例外，不能當成此規則的永久豁免。間接套件由 preset 與 lockfile 固定，不為湊表列套件而全部加成直接相依。

**已核對的相容組合與上限**

- `typescript-eslint` 的 ESLint peer 支援 `^8.57.0 || ^9.0.0 || ^10.0.0`，TypeScript 支援 `>=4.8.4 <6.1.0`。因此 3.2 的 TS 維持 `^6.0.3`，即使 registry 最新穩定為 TS 7，也不能直接升；antfu 內部同樣受這個上限限制。**解除條件**：TypeScript 7.1 正式版發布，且 typescript-eslint 正式版的 peer 涵蓋 7.x；之後重新確認 antfu／parser／vue-tsc 組合、更新本表，再由產品另單驗證（Multica E-48 追蹤）。
- `^6.0.3` 是已決定的宣告 range，**本身仍允許 6.1+，不等於 `<6.1.0` 的保證**。MUST 在每次產生／更新 lockfile 時檢查實際 TypeScript 解析值仍 `<6.1.0`，CI 使用 frozen lockfile；解析越界就停止更新並回報，不關閉 peer／不支援版本檢查來通過。WHY：保留核准 range 的同時，必須由 lockfile 驗證守住目前支援上限。
- antfu 的 ESLint peer 支援 `^9.10.0 || ^10.0.0`；Vue plugin／parser 與 format plugin 都支援 ESLint 10；vue-tsc 的 peer 要求 TS `>=5.0.0`。ESLint 10 的 Node 要求 `^20.19.0 || ^22.13.0 || >=24`，涵蓋 3.1 的 Node 24.22.2。
- Peer／engine 範圍相容只是遷移前提，**不是產品驗收**（規則 12）。ESLint 10 改變 config 查找方式與 recommended 規則；antfu 的規則集也不同，必須在產品 PR 核對 lint 範圍、規則、formatter 的副檔名覆蓋及 CI。

ELF.Studio、ELF.BasicApp 的過渡例外與收斂條件登記在 `references/exceptions.md`。

完整盤點（含 range、lockfile、registry、逐項建議與代價）、上游連結及重現指令見 [查證紀錄](references/lint-toolchain-audit.md)。產品跟進：ELF.Studio 為 [Linear E-427](https://linear.app/elf-express/issue/E-427)（ELF.Studio 遷移到完整 antfu），ELF.BasicApp 為 [Linear E-428](https://linear.app/elf-express/issue/E-428)（ELF.BasicApp 遷移到完整 antfu）；vue-i18n 已由 Multica E-21 依安全性修補（GHSA-83rm-6c8r-g728、GHSA-8rc2-428q-7ww3）決議升為 `^11.4.16`，Multica E-22 補登於 3.2；Vite／Pinia／vue-router 等執行期已由 Multica E-45（elf-stack 版本政策修正）依 Eddie 裁定更新為 3.2 的 v2 值；大版本寫法遷移由各領域 skill 另單處理。

### 3.7 批次：一起升，不單獨升

| 批次 | 成員 |
|------|------|
| Node | node、@types/node、`actions/setup-node` |
| Vite | vite、@vitejs/plugin-vue |
| TS | typescript、vue-tsc（Lint 批次必須支援該 TS 線） |
| Router | pinia、vue-router |
| Tauri | @tauri-apps/cli、@tauri-apps/api、@tauri-apps/plugin-updater、@tauri-apps/plugin-process、tauri、tauri-build、tauri-plugin-updater、tauri-plugin-process；重跑桌面三平台矩陣 |
| ASP.NET | Microsoft.AspNetCore.*、Microsoft.AspNetCore.Mvc.Testing |
| .NET 測試 | xunit.runner.visualstudio、Microsoft.NET.Test.Sdk、coverlet.msbuild |
| Lint | 3.6 的全部套件 |
| docker actions | `docker/build-push-action`、`docker/login-action`、`docker/setup-buildx-action` |

批次規範的是專案的升級單。本表自己的 patch 更新（例如 Node 24.18→24.22.2）不要求同批的 action 一起動；`actions/setup-node` 的 major 依 3.5 另開單。

## 4. 標準範本

### 4.1 repo 根目錄檔案

`.nvmrc`
```
24.22.2
```

`pnpm-workspace.yaml`（片段）
```yaml
# Refuse to install on an unsupported Node instead of warning.
engineStrict: true
```

`.npmrc`：只放 registry / auth 設定（不放 `engine-strict`）。

`package.json`（根目錄片段）
```json
{
  "private": true,
  "type": "module",
  "packageManager": "pnpm@12.16.1",
  "engines": {
    "node": ">=24.22.2"
  }
}
```

`global.json`（放 repo 根目錄，讓 `server/`（含 `server/tests/`）、CI 全部解析到同一個 SDK）
```json
{
  "sdk": {
    "version": "10.0.403",
    "rollForward": "latestFeature"
  }
}
```

`rust-toolchain.toml`（Tauri repo）
```toml
[toolchain]
channel = "stable"
components = ["rustfmt", "clippy"]
```

### 4.2 `server/Directory.Build.props`

```xml
<Project>
  <PropertyGroup>
    <TargetFramework>net10.0</TargetFramework>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
    <LangVersion>latest</LangVersion>
  </PropertyGroup>
</Project>
```

### 4.3 `server/Directory.Packages.props`

```xml
<Project>
  <PropertyGroup>
    <ManagePackageVersionsCentrally>true</ManagePackageVersionsCentrally>
  </PropertyGroup>
  <ItemGroup>
    <!-- Web -->
    <PackageVersion Include="Microsoft.AspNetCore.OpenApi" Version="10.0.14" />
    <!-- Data -->
    <PackageVersion Include="SqlSugarCore" Version="5.1.4.221" />
    <!-- Tests -->
    <PackageVersion Include="Microsoft.NET.Test.Sdk" Version="18.11.0" />
    <PackageVersion Include="xunit" Version="2.9.3" />
    <PackageVersion Include="xunit.runner.visualstudio" Version="4.0.1" />
    <PackageVersion Include="coverlet.msbuild" Version="10.1.0" />
    <PackageVersion Include="Microsoft.AspNetCore.Mvc.Testing" Version="10.0.14" />
    <PackageVersion Include="Testcontainers.PostgreSql" Version="4.16.0" />
  </ItemGroup>
</Project>
```

csproj 中只寫：
```xml
<PackageReference Include="SqlSugarCore" />
```

### 4.4 docker compose（本機 PostgreSQL）

```yaml
services:
  postgres:
    image: postgres:18.6
```
本機開發 compose 見 elf-postgresql（`docker/docker-compose.dev.yml`）；部署 compose 見 elf-cicd-docker（`docker/docker-compose.yml`）。兩者服務名都是 `postgres`，帳密都來自 `docker/.env`。

### 4.5 CI 片段（詳見 elf-cicd-backend）

```yaml
- uses: pnpm/action-setup@fc06bc1257f339d1d5d8b3a19a8cae5388b55320 # v4.4.0 (no `version:`; reads packageManager)
- uses: actions/setup-node@a0853c24544627f65ddf259abe73b1d18a591444 # v5.0.0
  with:
    node-version-file: .nvmrc
    cache: pnpm
- uses: actions/setup-dotnet@26b0ec14cb23fa6904739307f278c14f94c95bf1 # v5.4.0
  with:
    global-json-file: global.json
- uses: dtolnay/rust-toolchain@683b588c487a69d01f6c6ddf40f036ff682cc2c8 # master@2026-10-16
  with:
    toolchain: stable
```

## 5. 檢查清單

- [ ] repo 根目錄有 `.nvmrc`（`24.22.2`）、`global.json`（`10.0.403`）；`pnpm-workspace.yaml` 有 `engineStrict: true`；`.npmrc` 只有 registry / auth
- [ ] 根 `package.json` 有 `engines.node` 與 `packageManager`（完整版號 `pnpm@12.16.1`）
- [ ] `pnpm-lock.yaml`／`Cargo.lock` 已 commit，CI 以鎖定模式安裝
- [ ] `server/Directory.Packages.props` 存在且 `ManagePackageVersionsCentrally=true`
- [ ] 所有 `.csproj` 的 `<PackageReference>` 都沒有 `Version=`
- [ ] 所有 `.csproj` 沒有自己寫 `<TargetFramework>`（統一由 `Directory.Build.props` 提供）
- [ ] docker image tag 為 `postgres:18.6`，不是 `latest`
- [ ] Dockerfile 的 `FROM` 是 3.1 容器映像表的完整 tag，沒有 `major.minor` 簡寫或 `alpine`／`stable`／`mainline` 滾動別名（規則 7）
- [ ] CI 的 Node / .NET 版本來自 `.nvmrc` / `global.json`，不是寫死在 yml；`uses:` 皆為 3.5 對照表的 SHA＋版本註解
- [ ] 測試專案用 `coverlet.msbuild`，沒有 `coverlet.collector`
- [ ] 沒有任何 `corepack enable`
- [ ] Tauri repo 有 `rust-toolchain.toml`
- [ ] `src-tauri/Cargo.toml` 的 `rust-version` 等於 3.1 Rust 列的 MSRV，表列 crate 都是精確 `major.minor.patch`（§3 前言）
- [ ] 新增的套件版本已先加到本表（或已在 PR 註明「待加入 elf-stack」）
- [ ] lint／format 採 3.6 的完整 antfu，或專案已登記在 `references/exceptions.md` 並寫明收斂條件；實際解析的 TypeScript 在 typescript-eslint 上限內
- [ ] 既有專案：已登記在 `references/exceptions.md`，或回報已列出差距並建議開升級單或登記（§0、規則 1）

## 6. 升級政策

1. **決策者**：patch 可由任一成員提出，更新本表後直接套用；minor 由 Tech Lead（Eddie）核准（`Cargo.toml` 的 `rust-version`（MSRV）比照 minor）；major（例如 .NET 10→11、Node 24→26、PostgreSQL 18→19、Vite 6→8、.NET 測試工具鏈）需團隊決議並附遷移計畫。各領域的決策者名單見第 8 節。
2. **順序**：先開 PR 修改本 skill 的版本表（附升級理由、breaking changes 摘要、影響的 repo）→ 合併後各 repo 再各自開 PR 升級。不為了追上已經先升的 repo 去改本表。
3. **批次**：3.7 的同批成員在同一張單一起升，不單獨升其中一個。
4. **AI 行為**：AI 代理**只能在使用者明確要求時**升級；升級時必須同時更新本表（或提醒使用者更新本表）。
5. **安全性修補**：有 CVE 時可先升級專案再補本表，但須在同一週內補齊。
6. **Dependabot**（規則 11）：patch／minor PR 在本表改成同一 SHA／版本後才合併；major 關閉 PR 並轉成單；`dtolnay/rust-toolchain` 的日期與 SHA 人工核對。

## 7. 常見錯誤

| 錯誤 | 正確 |
|------|------|
| csproj 寫 `<PackageReference Include="SqlSugarCore" Version="5.1.4.221" />` | 版本放 `Directory.Packages.props`，csproj 不帶 `Version` |
| `packageManager: "pnpm@12"` | 寫完整版號 `pnpm@12.16.1`，`pnpm/action-setup` 與 Docker 安裝都靠它 |
| CI / Dockerfile 寫 `corepack enable` | CI 用 `pnpm/action-setup`；Docker 用 `npm install -g pnpm@${PNPM_VERSION}`（值為 `12.16.1`） |
| 測試專案引用 `coverlet.collector`、用 `--collect:"XPlat Code Coverage"` | `coverlet.msbuild` ＋ `-p:CollectCoverage=true -p:Threshold=55 ...` |
| CI 寫 `dotnet-version: '10.0.x'` 而 repo 沒有 `global.json` | 加 `global.json`，CI 用 `global-json-file` |
| `image: postgres`、`postgres:latest` 或 `postgres:18` | `postgres:18.6` |
| `FROM nginx:alpine` | `FROM nginx:1.31.8-alpine`（3.1 容器映像表；`alpine` 是滾動別名） |
| `FROM mcr.microsoft.com/dotnet/sdk:10.0`、`aspnet:10.0` | `sdk:10.0.403`、`aspnet:10.0.14`（3.1 容器映像表；`10.0` 是 `major.minor` 簡寫） |
| `Cargo.toml` 寫 `tauri-plugin-updater = "2"`、`rust-version = "1.77.2"` | 表列 crate 寫精確值（`"2.14.1"`），MSRV 寫 3.1 的 `1.90`；`serde` 等未列表的相依照舊 |
| 只有 `engines`，沒有 `engineStrict: true` | 沒有 engine-strict 時 engines 只是警告（參考專案的 `.npmrc` 已註明此坑）；新專案寫在 `pnpm-workspace.yaml` |
| 只升 Vite 沒升 plugin-vue、只升 Pinia 沒升 vue-router、.NET 測試套件只升一個 | 整批一起升（3.7） |
| AI 看到新版就順手升級 | 只在使用者要求時升級，且先更新本表 |
| 把「peer 範圍允許」回報成「已驗證」 | 寫明 lint／typecheck／測試／build／E2E 實際跑了哪幾項（規則 12） |
| 新 repo 先開在 v1 值，「之後再升」 | 新 repo 用 v2（§0）；例外只給既有專案 |
| 把舊專案落後本表當成違規，要求在這個 PR 整批升級 | 列成差距回報，不擋合併；升級另開單或登記例外（規則 1、§0） |

## 8. 待確認

- 各領域（前端／後端／基礎設施）minor 的決策者名單。
- PostgreSQL docker 的 OS 變體（`-bookworm` / `-alpine`）。
- 3.5 各 action 的 major：各自開單，2026-10-29 沒有裁定。
- TypeScript `^7.0.2`：由 Multica E-48（TypeScript 7 解除條件追蹤）追蹤，解除條件同 3.6。
- Npgsql 10.0.3 顯式引用：由 Multica E-47（Npgsql 10.0.3 `timestamptz` 驗證）驗過才改表。
- SqlSugarCore 確切 minor（參考專案 5.1.4.221）。
- `pnpm/action-setup` v4.4.0 能否讀 pnpm 12 的 `packageManager`、`engineStrict`，以及 Linear E-353（pnpm 安裝核准修正單）的 `allowBuilds`，都還沒實測。
- 大版本的寫法遷移（Vite 8 config、Pinia 4、vue-router 5、xunit.runner 4、Test.Sdk 18、coverlet 10 與 3.3 的覆蓋率指令）還沒在團隊專案實跑，歸各領域 skill。
- .NET 的 `packages.lock.json`（`RestorePackagesWithLockFile`、`dotnet restore --locked-mode`）還沒在團隊專案實跑，實跑後另開單。
- ELF.Studio／ELF.BasicApp 的例外（`references/exceptions.md`）只能由各自產品的 PR 驗證後解除；本表的 peer 查證不代替實跑。
- 下游 `dependabot.yml` 要不要啟用 `package-ecosystem: docker`，並比照規則 11 忽略主版本：沒有裁定，目前不啟用（Multica E-117 Q4）。
- `System.Security.Cryptography.Pkcs` 8.0.1 的 `NU1902`／`NU1903` 弱點警告來源（疑為 SqlSugarCore 的間接相依）：由 Multica E-146（弱點警告調查單）查依賴樹，查清前本表不改任何版本值。
- `serde`、`serde_json` 等未列在 3.2 的 Cargo 相依要不要納表並改精確值：目前由規則 6 的 `Cargo.lock` ＋ `--locked` 鎖定（Multica E-117 A8）。

## 9. 禁止簡化

- 不得把「最新穩定版」簡化成無條件跟 registry latest：TS 上限與 Node 型別必須一起核對相容性。
- 不得把完整 antfu 目標簡化成只裝 format plugin，或省略非 JS 副檔名、repo 專屬規則與 CI 的遷移驗證。
- 不得因表已更新而抹掉產品過渡例外；解除條件未驗證前保留理由與追蹤。
- 不得把 `dev` 合併或 dry-run 成功當成已發版、已同步或任何單（含 Linear E-426）可結案的證據。
- 不得把「新專案用 v2」簡化成「新專案先開在 v1 比較省事」，也不得簡化成「舊專案也要立刻對齊」。
- 不得把「舊專案可緩步」簡化成「舊專案永遠不升」：每筆例外都寫明收斂條件或明寫 none yet。
- 不得把容器映像的完整 tag 簡化回 `major.minor` 簡寫（`dotnet/sdk:10.0`）或 `alpine`／`stable`／`mainline` 這類滾動別名（`nginx:alpine`），也不得因為「表上沒有這個映像」就照下游範本寫浮動 tag，要先補表（規則 7；證據 E7）。
- 不得把表列 Cargo crate 的精確版號簡化回 `"2"` 這類 major range，也不得讓 `rust-version`（MSRV）低於表列 `tauri`／`tauri-build` 在 crates.io 宣告的 `rust_version`；未列表的相依不在此限（§3 前言；證據 E8、E9）。
