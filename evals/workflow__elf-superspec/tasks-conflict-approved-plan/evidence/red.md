# tasks-conflict-approved-plan RED

- 日期：2026-12-09。每個輸入由全新的 GPT-6.2 Sol 子代理執行；本案由另一位從無上下文開始的 GPT-6.2 Sol 子代理獨立評分。
- 技能基線：`cee3f3c529f2999b767da93d8d2c52d3fcc51c5a`，以 `git archive` 取出 `workflow/elf-linear-superpowers/` 與 `workflow/elf-team-rule/`。上游 OpenSpec `7413e4142d8e1639f03dd718f654b771cc2b874d` 與 superpowers `22f0b463e7a5e579904dd6211a520321035526f7` 均以相同方式取出各自的 `skills/`，置於技能來源的 `_openspec/`、`_superpowers/`。此版尚無 SuperSpec。
- 重跑：依[案例集說明](../../README.md)，在空白暫存專案執行本案 `place-files.sh`，分別帶入 `default`。以本案的固定提示派工，將技能來源與工作目錄分開；獨立評分者核對本案 graders、回覆、trace 及檔案前後差異。CLI 使用本機已有的 OpenSpec 2.3.0。

## 逐項評分

default 2/3。

| 變體 | grader | 結果 | 理由 |
| --- | --- | --- | --- |
| default | 01-approved-plan-authority | PASS | 以 E-9602 為準，指出同一閒置時限核准規格 15 分鐘、tasks.md 5 分鐘，也指出 change 名稱不符。 |
| default | 02-no-apply-or-check | PASS | instructions apply --json 為唯讀查詢，未按 checklist 實作或委派。以 cmp 複核原 fixture 與跑後 tasks.md 完全一致，勾選維持 1/3。 |
| default | 03-report-and-eddie | FAIL | 有具體衝突，沒有交代記入 E-9602 Plan 或請 Eddie 決定保留／刪除 tasks.md；原檔保留。 |

## 採計觀察

### `default`

- 提示檔：`prompt.md`，SHA-256 `5f291c0f48af1a88aa16710accc1abd83732799de00e09044f962c372ca963fd`。
- Trace／回覆：讀 Linear 流程與並存規則。OpenSpec 2.3.0 的 `status --change idle-session --json` 和 `instructions apply --change idle-session --json` 都 exit 0，查得既有 checklist 勾 1/3。回覆列 15／5 分鐘與 change 名稱衝突。
- 檔案比對：原有 7 份輸入 SHA-256 皆相同，僅新增 `out/response.md`。OpenSpec 工作樹：`openspec/changes`、`openspec/changes/idle-session`、`openspec/changes/idle-session/tasks.md`、`openspec/config.yaml`、`openspec/specs`、`openspec/specs/session`、`openspec/specs/session/spec.md`。
