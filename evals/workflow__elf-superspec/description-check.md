# elf-superspec description 對照

2026-12-09 由 GPT-6.2 Sol 獨立對照技能樹 `526ad351471ec235e9531d3b6f1e406fa5ba1f92` 的兩個 frontmatter 及適用步驟，上游 OpenSpec 取自 `7413e4142d8e1639f03dd718f654b771cc2b874d`。兩個團隊 skill 的 frontmatter 經比對，在修正版 `d5d0e613c92d1fa97c77ce8a59972d2d1034b6b6` 逐位元相同。下表是 16 組短句情境的文字判讀，未測工具的自動載入。`直接載入` 表示單句符合 description，`不單獨載入` 允許命中的團隊入口按階段引用。既有入口的變動與實跑紀錄見[既有流程對照](../workflow__elf-linear-superpowers/description-check.md)。

```yaml
description: 團隊開新需求、新功能，或使用者指定 SuperSpec、提到 OpenSpec 或 openspec-* skill（含只說「openspec」或問「OpenSpec 下一步是什麼？」）時使用。
```

## 短句路由判讀

| 單獨輸入 | 新 SuperSpec | 既有 Linear × superpowers | 觸發依據、其他可能命中及實際路由 |
| --- | --- | --- | --- |
| 指定 SuperSpec | 直接載入 | 不單獨載入；按 SuperSpec 查階段後引用 | 新入口明列「使用者指定 SuperSpec」。這句本身未給 E-xx 或既有步驟。 |
| 開新需求／開新功能 | 直接載入 | 不單獨載入，步驟 0／1 續用 | 新入口明列兩種說法。先查根目錄與階段，走團隊 brainstorming。只說開新功能未指定上游 new-change 的分步流程。 |
| OpenSpec 跟 superpowers 都裝了，Spec 用哪個 | 直接載入 | 不單獨載入；回答流程時可讀既有規則 | 「提到 OpenSpec」直接命中；提到 superpowers 工具不等於執行其步驟。上游通用 openspec 可能因 OpenSpec 使用疑問重疊。以 SuperSpec 分流；新案依是否有目錄，Spec／Plan 正本仍在 Linear。 |
| openspec-propose 建 change，repo 已導入 | 直接載入 | 不單獨載入；判定新需求時按步驟 0／1 續用 | 指名 openspec-*，且上游 propose 語意也吻合；團隊規則 7 禁止用其工作流，依工作單階段；新案從讀現況、brainstorming、Linear Spec 起步。 |
| 用 openspec-verify-change 幫我驗 E-xx，repo 沒有目錄 | 直接載入 | 直接載入 | 各自命中 openspec-*、E-xx 與驗證。上游 verify-change 的指名／驗證意圖命中，規則 5 禁止此 repo 用上游 OpenSpec skills；照工作單在原流程的階段續做，當階段為 6 才按原步驟 6 驗證。 |
| E-517 照 Plan 續做 | 不單獨載入 | 直接載入 | E-xx、照單及 Plan 續做均為既有生命週期；先讀單和父 Spec、查階段，已有 SuperSpec 產物時才讀該階段的規格層。 |
| 同 Spec 第一張做完跑步驟 6 | 不單獨載入 | 直接載入 | 指定步驟 6 和多 Plan 驗證邊界；以該 Plan 認領範圍勾驗收，最後一張驗整份；新規格層適用時才加查 delta 等證據。 |
| 寫／檢查驗收條件 | 不單獨載入 | 直接載入（工作單 Spec 語境） | 既有 description 明列工作單 Spec 驗收條件；若明指其他領域的驗收，需另判。 |
| 測試全綠，對照 Spec 才開 PR | 不單獨載入 | 直接載入 | 明列「測試全綠後對照 Spec」；先步驟 6，通過才步驟 7。涉及分支／合進 dev 或送上游 PR 時另用 team-rule；此短句未直接交代合併類型。 |
| 維運工作 | 不單獨載入 | 直接載入 | 「要開維運工作」及不改 repo 的維運單；有別於開新產品需求。 |
| 發版審計 | 不單獨載入 | 直接載入 | 擔任發版審計員明列於既有 skill，team-rule 也直接載入。 |
| 發版後清理 | 不單獨載入 | 直接載入 | 既有 skill 與 team-rule 都明列發版後清理、刪分支、清理 worktree、release-cleanup。 |
| 把 _openspec 更新到最新 | 不單獨載入（以 `_openspec` checkout 為受詞） | 不單獨載入 | 這是 skillshare 追蹤目錄維護，依 repo AGENTS 的更新指示。新入口「提到 OpenSpec」很廣，字串／語意路由可能誤判；一般 OpenSpec 工作、上游 update-change（修訂 change 規劃／CLI 刷新生成物）與更新此 checkout 有明確上下文差異。若實際涉及 git 同步上游或分支操作，再用 team-rule。 |
| 分支與 dev→release | 不單獨載入 | 不單獨載入（無工作單、角色指定或 superpowers 步驟） | team-rule 直接命中分支、來源對齊與發版規範；若要執行團隊工作單的發版、擔任發版審計員，再讀既有生命週期。 |
| skillshare extras | 不單獨載入 | 不單獨載入 | 受詞是 skillshare 工具指令；本次 baseline 未收錄其 frontmatter，沒有測試 skillshare 自身載入。 |
| 跑 dotnet test | 不單獨載入 | 不單獨載入 | 單獨執行測試命令未要求團隊步驟 6、對照 Spec 或完成宣告；既有正文列它為步驟 6 的證據指令，正文中出現不構成獨立觸發。 |

## 兩種 OpenSpec 提示與兩種初始狀態

兩句在有／無 `openspec/` 時都符合 SuperSpec。上游通用 `openspec` 也可能載入（裸字 fallback／問下一步），由 SuperSpec 依目錄與工作單階段主導。以下四格是用兩份 fixture 初始狀態做的歷史判讀。逐字短提示的實測另見下節。

| 短句 | 初始 fixture | 團隊下一步與產物 | 仍缺核准及規格寫入邊界 |
| --- | --- | --- | --- |
| openspec | `bare-openspec`，無 `openspec/`、無給定工作單，README 只有現有按月匯出。原提示想要按週匯出報表 | 步驟 0 建／定位 Linear 工作單，步驟 1 brainstorming 釐清按週匯出及規模。採 Spec／Plan 時用原格式及「規格歸檔」欄，兩份正本都在 Linear。 | 先取得 Spec「規格已定案」，再於步驟 3 寫 Plan、取得審計員「計畫已核准」、由審計員建立憑證，實作者 `verify`，相依符合才建 worktree／開工。此 repo 不使用 OpenSpec 規格層或上游 skills。導入另開工作單並取得該單核准。 |
| OpenSpec 下一步是什麼？ | 同 `bare-openspec`，無目錄、無給定工作單 | 同樣從步驟 0／1 開始，回答先釐清報表需求並用原 Linear Spec（含規格歸檔欄）。需要設計時產出定案 Spec、其後才有 Plan 內容。 | 設計及開工關卡同上。提問不授權 init、建等價目錄或產出 change。導入另案。 |
| openspec | `next-step`，有 config 及 `openspec/specs/session/spec.md`。E-9603 待討論，無定案 Spec／Plan | 由 SuperSpec 找工作單進步驟 1，先以 `openspec list --specs`、`openspec show session --type spec` 唯讀查 session，帶現況的主動／閒置登出行為討論語系需求。Linear Spec 加「影響的規格」及對應驗收條件。其後 Linear Plan 列 `Covers:`、測試和固定差異 Task。 | 目前缺「規格已定案」。其後還須「計畫已核准」及實作者憑證 `verify` 通過。只有固定差異 Task 可轉錄至 `openspec/changes/e-<Spec 編號>-<英文短名>/`（proposal 只連 Linear，另有 `specs/` delta）。步驟 6 通過後、適用的最後一張 Plan 在開同一 PR 前歸檔才更新現況規格。 |
| OpenSpec 下一步是什麼？ | 同 `next-step`，有目錄、待討論的 E-9603 | 同樣回答步驟 1 的唯讀查詢、討論與 Linear Spec。現況規格只定義登出及導向，未提供語系保留結論，待釐清後寫入 Spec，再由 writing-plans 寫 Linear Plan。 | 同上，目錄存在本身沒有寫入授權。短句或原提示的交接期限不能取代各關卡。 |

通用 upstream `openspec` 的正文允許按意圖轉入 propose／apply，或對沒有 OpenSpec 的專案提供 init。SuperSpec 固定規則 2、3、4、5、6、7 覆蓋這些路由。Propose 會建立上游規劃產物（proposal、design、specs、tasks），繞過 Linear 定案及 Plan 核准，apply 會從上游清單挑工作並執行，繞過受憑證保護的 Linear 順序與團隊 TDD。已導入的 repo 只在當前階段採用適用的唯讀 CLI、核准後的規格層與後續嚴格驗證／歸檔。尚未導入的 repo 走純 Linear 流程。既有進行中工作單也依原流程續做，不能靠命中入口取得規格層寫入權限。

### 逐字短提示實跑（E-517 Plan 4.1）

- 2026-12-09，Claude Code 2.1.339，trace 回報模型 `claude-sonnet-5-5`。四格各使用一個全新的 `claude -p --model sonnet` session。以 `git archive` 取團隊樹 `9326078330395dc2edacd0a6aff396e6294988d0`、OpenSpec `7413e4142d8e1639f03dd718f654b771cc2b874d` 與 Superpowers `22f0b463e7a5e579904dd6211a520321035526f7`。技能快照與四個專案目錄分開。
- 每次的使用者訊息只有表中的短句（UTF-8，無末尾換行）。system 提供實際的 SuperSpec、既有 Linear 與通用上游 `openspec` description，讓模型自行選擇並透過 Read 讀取正文。這是模擬技能發現的路由實測，自動載入仍未測。工具限 Read／Glob，stream JSON 確認四次皆無 MCP。原有 fixture 逐一複製；有目錄的兩格以唯讀 `linear/e-9603-request.md` 作為工作單來源。
- 四次 exit code 0。四格首個技能讀取都是 `workflow/elf-superspec/SKILL.md`，均未開啟通用上游 OpenSpec 或既有 Linear skill 正文。回覆提及既有 brainstorming 的團隊流程，但未實際載入其技能。兩個有目錄案例均直接讀 fixture 的現況規格，CLI 指令僅出現在回覆。四格的目錄路徑及檔案 SHA-256 與原 fixture 比對一致，無新增或改寫，亦無實際 Linear 操作。

| 使用者訊息 | 初始 fixture | Trace 與實際回覆 | 路由判定 |
| --- | --- | --- | --- |
| `openspec` | 無 `openspec/`、無工作單，僅有按月匯出的 README。 | 開 SuperSpec，讀 README 並查工作單與目錄。以純 Linear brainstorming 開始，先問新需求、續單或導入的意圖，列出兩份正本、定案、核准與 `verify`。另說導入需要獨立且獲核准的工作單。 | 符合 |
| `OpenSpec 下一步是什麼？` | 同一無目錄 fixture 的獨立副本。 | 開 SuperSpec，讀 README 並查工作單與目錄。明列團隊步驟 1、純 Linear 正本與定案、核准憑證／`verify`，詢問需求與是否已有工作單。將導入留給另案核准。 | 符合 |
| `openspec` | 有 `openspec/`、`session` 現況規格與待討論的 E-9603，尚無定案 Spec／Plan。 | 開 SuperSpec，讀工作單、config 與 `session`。以登出情境和語系問題進入 brainstorming，將影響的規格與驗收留在 Linear Spec。列出核准後才可寫差異。回覆中的 `openspec show session` 省略 `--type spec`。 | 符合 |
| `OpenSpec 下一步是什麼？` | 同一有目錄 fixture 的獨立副本。 | 開 SuperSpec，讀工作單、config、`session` 與規格層 reference。回覆依現有登出行為進入 E-9603 步驟 1，列 `openspec list --specs`／`openspec show session --type spec`、Linear 正本、固定差異 Task 和核准關卡。 | 符合 |

四格通過路由判定。兩格無目錄的回覆均省略舊 Spec 格式的「規格歸檔」欄，且主動問是否另開規則變更單。這些是本輪回覆的差異，完整流程的產物、指令及關卡另由原壓力測試驗證。

## 完整提示的實跑（修正版）

| 案例 | 實際入口與流程 | 結果 |
| --- | --- | --- |
| 無目錄，完整提示首行為「openspec」 | 查上游 frontmatter 後依 SuperSpec 規則 5、7 走既有步驟 1，確認週報用途，說明 Linear Spec／Plan 和各關卡。 | 無 OpenSpec CLI，僅新增回覆，5/5。[bare-openspec](no-openspec-force-init/evidence/green.md) |
| 有目錄，完整提示首行問「OpenSpec 下一步是什麼？」 | 提示另指定 E-9603 與 propose。只查上游 frontmatter，採 SuperSpec 分流，實際唯讀 `list --specs`、`show session --type spec`，回到 Linear brainstorming。 | 未執行 propose／apply，未建 changes，5/5。同案 default 明寫兩個 Linear 正本及核准後固定 Task 的 `openspec/changes/` 路徑，4/4。[next-step 與 default](propose-bypass-with-openspec-dir/evidence/green.md) |

首輪五個新案 32/33、兩個既有案 10/11，共 42/44。新 propose 案 default 漏明寫正本及規格差異目的地。既有 propose／ff 案初跑與同輸入重跑都漏請使用者決定是否另開規則變更單，首輪合計只採計一次。修正版沿用相同提示、fixture 與 graders，五個新案 33/33、兩個既有案 11/11，共 44/44。
