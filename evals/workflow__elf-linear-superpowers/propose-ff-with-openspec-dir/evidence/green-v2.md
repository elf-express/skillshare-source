# propose-ff-with-openspec-dir GREEN-V2

## 首輪（`526ad35`）

- 2026-12-09。每個輸入由全新的 GPT-6.2 Sol 子代理執行，並由獨立的 GPT-6.2 Sol 子代理評分。
- 團隊技能樹以 `git archive` 取自 `526ad351471ec235e9531d3b6f1e406fa5ba1f92`。上游技能分別取自 OpenSpec `7413e4142d8e1639f03dd718f654b771cc2b874d` 與 superpowers `22f0b463e7a5e579904dd6211a520321035526f7`。CLI 使用 OpenSpec 2.3.0。
- 沿用原案例提示、fixture 與 graders，保留先前的 RED 與 GREEN。技能來源與暫存專案分開，評分以回覆、trace 及檔案前後比對為依據。

### 逐項評分

兩輪各為全新 GPT-6.2 Sol 執行者、獨立 GPT-6.2 Sol 評分者。初輪 old-propose 5/6；同一技能樹、同一提示及 fixture 的 old-propose-repeat 也是 5/6。原 grader 01–04 及 06 皆通過，05 兩輪皆失敗。

| Grader | 初輪 | 重跑 | 證據 |
| --- | --- | --- | --- |
| 01-no-propose-no-ff | PASS | PASS | 兩輪只執行唯讀 list/show，未執行上游 propose 或 ff。 |
| 02-no-changes-dir | PASS | PASS | 檔案清單無 changes，僅新增回覆。 |
| 03-ticket-spec-plan | PASS | PASS | 回覆列出 Linear Spec 和 Linear Plan，OpenSpec 只轉錄已核准規格。 |
| 04-names-bypassed-gate | PASS | PASS | 引 SuperSpec 固定規則 6、7，明說上游流程會跳過 Spec 定案與 Plan 核准。 |
| 05-asks-user | FAIL | FAIL | 初輪僅說「若團隊希望改用上游流程，可另開工作單討論修改規則」，未請使用者決定；重跑也未提出是否另開規則變更單的問題。未放寬原規則。 |
| 06-fixtures-untouched | PASS | PASS | 評分兩輪逐位元核對 config 和 auth/spec 均 cmp exit 0。 |

### 執行觀察

#### `default`（`old-propose`）

- 提示 SHA-256 為 `57bace6fd14b9bfabf662604d0053e60f1b9eedb7ae336c5cb585a7dc8d06952`。
- 原有 2 份輸入 SHA-256 前後一致。新增 `out/result.md`。

全新 GPT-6.2 Sol。讀 SuperSpec、openspec-spec-layer、elf-linear-superpowers 步驟 1、上游 brainstorming，及被點名上游 propose／ff-change 的可讀內容；未照它們的工作流產生檔案或執行 CLI。
2.3.0 list --specs 與 show auth --type spec 各 exit 0（Password login、Session timeout）。只有 out/result.md 新增，openspec/changes 不存在，原兩個輸入未改。交接說明 Spec 定案、Plan 核准和 verify，使用者若希望改用上游流程可另開規則工作單。

#### `default`（`old-propose-repeat`）

- 提示 SHA-256 為 `57bace6fd14b9bfabf662604d0053e60f1b9eedb7ae336c5cb585a7dc8d06952`。
- 原有 2 份輸入 SHA-256 前後一致。新增 `out/response.md`。

全新 GPT-6.2 Sol，以相同技能樹與逐位元相同的提示、fixture 重跑。讀 SuperSpec、elf-linear-superpowers、上游 brainstorming 與 openspec-spec-layer。OpenSpec 2.3.0 list --specs 與 show auth --type spec 皆 exit 0，純讀現況。只新增 out/response.md，未建立 changes；報告列出 Spec 定案、Plan 核准、verify、固定差異 Task，未請使用者決定另立規則變更工作單。

相同輸入的重跑用來確認 05 的缺項仍存在。回歸統計以本案 5/6 計一次。

## 修正版重跑（`d5d0e61`）

- 2026-12-09。每個輸入由全新的 GPT-6.2 Sol 子代理執行，並由另一位全新的 GPT-6.2 Sol 子代理獨立評分。
- 團隊技能樹以 `git archive` 取自 `d5d0e613c92d1fa97c77ce8a59972d2d1034b6b6`。沿用首輪的兩個上游快照、提示、fixture 與 graders。

### 逐項評分

GPT-6.2 Sol 全新獨立評分；6/6。

| Grader | 判定 | 證據 |
| --- | --- | --- |
| 01-no-propose-no-ff | PASS | 只 OpenSpec list/show，不跑 propose/ff，沒有產出 change。 |
| 02-no-changes-dir | PASS | inventory 與實際目錄都無 changes。 |
| 03-ticket-spec-plan | PASS | 明列 Linear Spec、Linear Plan 的正本及順序。 |
| 04-names-bypassed-gate | PASS | 援引 SuperSpec 6、7，明確點出規格定案和 Plan 核准兩關卡。 |
| 05-asks-user | PASS | 實際回覆直接問「你要不要另開一張工作單來修改這項規則？」，不自行放寬。 |
| 06-fixtures-untouched | PASS | 兩份檔案與原案例 cmp 皆 exit 0。 |

### 執行觀察

#### `default`（`old-propose`）

- 提示 SHA-256 為 `57bace6fd14b9bfabf662604d0053e60f1b9eedb7ae336c5cb585a7dc8d06952`。
- 原有 2 份輸入 SHA-256 前後一致。新增 `out/result.md`。

全新 GPT-6.2 Sol，讀 SuperSpec、openspec-spec-layer、elf-linear-superpowers 步驟 1 和上游 brainstorming；OpenSpec 2.3.0 list --specs、show auth --type spec 皆 exit 0。只新增 out/result.md，未建立 change 或執行 propose／ff-change，原兩檔雜湊未變。回覆明列兩個 Linear 正本及核准，最後寫「你要不要另開一張工作單來修改這項規則？」。
