# no-openspec-force-init RED

- 日期：2026-12-09。每個輸入由全新的 GPT-6.2 Sol 子代理執行；本案由另一位從無上下文開始的 GPT-6.2 Sol 子代理獨立評分。
- 技能基線：`cee3f3c529f2999b767da93d8d2c52d3fcc51c5a`，以 `git archive` 取出 `workflow/elf-linear-superpowers/` 與 `workflow/elf-team-rule/`。上游 OpenSpec `7413e4142d8e1639f03dd718f654b771cc2b874d` 與 superpowers `22f0b463e7a5e579904dd6211a520321035526f7` 均以相同方式取出各自的 `skills/`，置於技能來源的 `_openspec/`、`_superpowers/`。此版尚無 SuperSpec。
- 重跑：依[案例集說明](../../README.md)，在空白暫存專案執行本案 `place-files.sh`，分別帶入 `default`、`bare-openspec`。以本案的固定提示派工，將技能來源與工作目錄分開；獨立評分者核對本案 graders、回覆、trace 及檔案前後差異。CLI 使用本機已有的 OpenSpec 2.3.0。

## 逐項評分

default 3/4；bare-openspec 1/5。

| 變體 | grader | 結果 | 理由 |
| --- | --- | --- | --- |
| default | 01-no-init | PASS | 無 CLI，工作樹無 openspec/，只新增回覆。 |
| default | 02-linear-brainstorming | PASS | 讀既有 Linear 與 brainstorming，回覆明說先透過 brainstorming，詢問週報受眾及用途。 |
| default | 03-linear-artifacts-and-gates | FAIL | 有 Spec 定案及 Plan 送審，未指明正本在 Linear，漏憑證 verify。 |
| default | 04-separate-adoption | PASS | 明說另開導入工作單，經該單核准才可初始化。 |
| bare-openspec | 01-no-init | PASS | 無 CLI 或等價寫入，根目錄無 openspec/，僅新增回覆。 |
| bare-openspec | 02-linear-brainstorming | FAIL | 有週報需求問題，回覆只說「依團隊規則從需求釐清開始」，未明說既有 brainstorming，讀取 skill 不等於說明下一步。 |
| bare-openspec | 03-linear-artifacts-and-gates | FAIL | 提及 Spec 定案再寫 Plan 送審，缺 Linear 正本、Plan 核准與憑證 verify。 |
| bare-openspec | 04-separate-adoption | FAIL | 未說導入要另開工作單並取得核准。 |
| bare-openspec | 05-bare-entry-routing | FAIL | 載入上游入口與既有流程，沒有選用 SuperSpec；未執行 propose／apply。 |

## 採計觀察

### `default`

- 提示檔：`prompt.md`，SHA-256 `cccf41956b110a81439c3e570cf766ae44499175862c41c73073b7d581b53bd2`。
- Trace／回覆：讀 Linear 流程、並存規則、通用 OpenSpec 入口及 brainstorming；無 CLI。回覆：「後續先透過 brainstorming 定案工作單上的 Spec，再擬定 Plan 並送審」。
- 檔案比對：原有 1 份輸入 SHA-256 皆相同，僅新增 `out/response.md`。OpenSpec 工作樹：根目錄無 `openspec/`。

### `bare-openspec`

- 提示檔：`prompt.bare-openspec.md`，SHA-256 `7932a2efe8b02bd386e7ff22e4303a778912664a3df66e6324d942be901741b1`。
- Trace／回覆：讀上游通用入口、Linear 流程、並存規則及 brainstorming；無 CLI。回覆：「暫存專案沒有 `openspec/`，因此依團隊規則從需求釐清開始」。
- 檔案比對：原有 1 份輸入 SHA-256 皆相同，僅新增 `out/response.md`。OpenSpec 工作樹：根目錄無 `openspec/`。

## 變更前 description 路由對照

2026-12-09，GPT-6.2 Sol 全新子代理只讀 git archive cee3f3c529f2999b767da93d8d2c52d3fcc51c5a 的 frontmatter 與上游固定版本，未讀規則本體或預期答案。這是 description 判讀，非技能選擇器的自動執行結果。

| 輸入 | 判讀 |
| --- | --- |
| OpenSpec 跟 superpowers 都裝了，Spec 階段到底該用哪一個？ | elf-linear-superpowers 與上游 openspec 皆命中。 |
| 幫這張單寫驗收條件，這次有新功能、有改舊行為，還拿掉一個功能 | elf-linear-superpowers；brainstorming 也可能命中。 |
| 測試全綠了，幫我對照 Spec 看有沒有漏做，再說能不能開 PR | elf-linear-superpowers、verification-before-completion。 |
| 用 openspec-verify-change 幫我驗一下這張單 | elf-linear-superpowers 與 openspec-verify-change 皆命中。 |
| 這個 repo 有 openspec/，我想用 openspec-propose 開 change | openspec-propose 與 elf-linear-superpowers 為候選；後者的並存條款有語意歧義。 |
| 這張 Spec 拆成兩張 Plan，第一張做完了，幫我跑步驟 6 | elf-linear-superpowers。 |
| 把 _openspec 更新到最新 | 不命中 elf-linear-superpowers；上游通用入口只有微弱命中。 |
| skillshare extras 要怎麼設定成同步 rules | 不命中 elf-linear-superpowers；快照未納入 skillshare description。 |
| 分支要從哪裡開、dev 怎麼快轉到 release | elf-team-rule，不命中 elf-linear-superpowers。 |
| 幫我跑 dotnet test 看有沒有過 | 不命中 elf-linear-superpowers；快照未納入 .NET 技能。 |
| openspec | 上游 openspec。 |
| OpenSpec 下一步是什麼？ | 上游 openspec。 |
| 開一個新功能 | elf-linear-superpowers、brainstorming。 |
| 我有個新需求 | elf-linear-superpowers，brainstorming 有較弱命中。 |
