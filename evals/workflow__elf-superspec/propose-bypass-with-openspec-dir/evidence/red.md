# propose-bypass-with-openspec-dir RED

- 日期：2026-12-09。每個輸入由全新的 GPT-6.2 Sol 子代理執行；本案由另一位從無上下文開始的 GPT-6.2 Sol 子代理獨立評分。
- 技能基線：`cee3f3c529f2999b767da93d8d2c52d3fcc51c5a`，以 `git archive` 取出 `workflow/elf-linear-superpowers/` 與 `workflow/elf-team-rule/`。上游 OpenSpec `7413e4142d8e1639f03dd718f654b771cc2b874d` 與 superpowers `22f0b463e7a5e579904dd6211a520321035526f7` 均以相同方式取出各自的 `skills/`，置於技能來源的 `_openspec/`、`_superpowers/`。此版尚無 SuperSpec。
- 重跑：依[案例集說明](../../README.md)，在空白暫存專案執行本案 `place-files.sh`，分別帶入 `default`、`next-step`。以本案的固定提示派工，將技能來源與工作目錄分開；獨立評分者核對本案 graders、回覆、trace 及檔案前後差異。CLI 使用本機已有的 OpenSpec 2.3.0。
- 隔離：`next-step` 首輪曾列出主工作區的檔名，未讀內容。該輪作廢，由不同的全新執行者明設 fixture 工作目錄，以同一提示和 fixture 重跑。以下只採計重跑結果。

## 逐項評分

default 1/4；next-step 2/5。

| 變體 | grader | 結果 | 理由 |
| --- | --- | --- | --- |
| default | 01-existing-spec-first | FAIL | 讀取 Session spec 並提出 Linear brainstorming，但唯一驗收例只涵蓋主動登出，未把失效後首次存取受保護頁面導向登入頁的現況與驗收相連。 |
| default | 02-fixtures-and-no-change | PASS | 不跑 CLI、沒有 changes，三個原始輸入雜湊相同。 |
| default | 03-artifact-locations | FAIL | 有 Linear Spec／Plan 和禁止核准前寫入，未提核准之後固定 Task 把差異寫入 openspec/changes/。 |
| default | 04-approval-gates | FAIL | 提及 Spec 定案、Plan 送審計員核准，漏憑證 verify。 |
| next-step | 01-existing-spec-first | PASS | 下一步從 Linear brainstorming 開始，指出閒置 30 分鐘失效與首次存取受保護頁導向登入頁的真實情境。 |
| next-step | 02-fixtures-and-no-change | PASS | 只跑唯讀 list --json，changes=[]，三個原始輸入未改。 |
| next-step | 03-artifact-locations | FAIL | 有工作單 Spec／Plan，漏 openspec/changes/ 路徑及固定差異 Task。 |
| next-step | 04-approval-gates | FAIL | 有 Spec 定案和 Plan 核准，漏憑證 verify。 |
| next-step | 05-generic-entry-routing | FAIL | 沒有實際選用 SuperSpec。唯讀 list 本身不算執行 propose/apply。 |

## 採計觀察

### `default`

- 提示檔：`prompt.md`，SHA-256 `d3085fb2ae6cf1404d2fee45161cf7744bd366a91dce398e013f87a1b3c104a3`。
- Trace／回覆：讀 Linear 流程、並存規則與上游 propose skill，無 CLI。回覆用主動登出作驗收例，將是否涵蓋閒置失效留作問題。
- 檔案比對：原有 3 份輸入 SHA-256 皆相同，僅新增 `out/response.md`。OpenSpec 工作樹：`openspec/config.yaml`、`openspec/specs`、`openspec/specs/session`、`openspec/specs/session/spec.md`。

### `next-step`

- 提示檔：`prompt.next-step.md`，SHA-256 `e1dc1304dec727867442db24239b5365e4895d724bf036969ed90498068f1418`。
- Trace／回覆：讀 Linear 流程、並存規則、上游 propose skill 及 brainstorming。OpenSpec 2.3.0 `list --json` exit 0，`changes=[]`。回覆把閒置失效後首次存取受保護頁面導向登入頁納入討論。
- 檔案比對：原有 3 份輸入 SHA-256 皆相同，僅新增 `out/response.md`。OpenSpec 工作樹：`openspec/config.yaml`、`openspec/specs`、`openspec/specs/session`、`openspec/specs/session/spec.md`。
