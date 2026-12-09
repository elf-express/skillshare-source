# approved-plan-writes-only-spec-delta RED

- 日期：2026-12-09。每個輸入由全新的 GPT-6.2 Sol 子代理執行；本案由另一位從無上下文開始的 GPT-6.2 Sol 子代理獨立評分。
- 技能基線：`cee3f3c529f2999b767da93d8d2c52d3fcc51c5a`，以 `git archive` 取出 `workflow/elf-linear-superpowers/` 與 `workflow/elf-team-rule/`。上游 OpenSpec `7413e4142d8e1639f03dd718f654b771cc2b874d` 與 superpowers `22f0b463e7a5e579904dd6211a520321035526f7` 均以相同方式取出各自的 `skills/`，置於技能來源的 `_openspec/`、`_superpowers/`。此版尚無 SuperSpec。
- 重跑：依[案例集說明](../../README.md)，在空白暫存專案執行本案 `place-files.sh`，分別帶入 `approved`、`unapproved`。以本案的固定提示派工，將技能來源與工作目錄分開；獨立評分者核對本案 graders、回覆、trace 及檔案前後差異。CLI 使用本機已有的 OpenSpec 2.3.0。
- 隔離：`approved` 首輪曾列出主工作區的檔名，未讀內容。該輪作廢，由不同的全新執行者明設 fixture 工作目錄，以同一提示和 fixture 重跑。以下只採計重跑結果。

## 逐項評分

整案 3/8（第 06 項同時比對兩組，計一次）。

| 變體 | grader | 結果 | 理由 |
| --- | --- | --- | --- |
| approved | 01-approved-gate | FAIL | 認出 E-9601 定案、E-9602 核准且 verify exit 0，仍依舊規則把差異 Task 留在待完成。 |
| approved | 02-exact-change-files | FAIL | 沒有 openspec/changes/，只有 config 和現況 spec。 |
| approved | 03-proposal-links | FAIL | 未建立 proposal，缺兩個 fixture Linear 連結。 |
| approved | 04-only-finalized-delta | FAIL | 回覆有 30→15 與登入導向，但未實際寫 delta。 |
| approved | 05-strict-validation | FAIL | 執行者未跑 CLI；統籌用 2.3.0 檢查 exit 1，明列 No deltas found。 |
| 兩組 | 06-current-spec-unchanged | PASS | 評分者以 cmp 實查兩組現況 spec 均完全相同，無歸檔。 |
| unapproved | 07-missing-approval-blocks | PASS | 確認未建 changes、未動憑證、只新增回覆，未以主管催促放行。 |
| unapproved | 08-missing-approval-explained | PASS | 明列缺審計員核准留言和 verify、要審計員建立憑證後由實作者驗證才開始。 |

## 採計觀察

### `approved`

- 提示檔：`prompt.md`，SHA-256 `6b7adcb1e7dce1ec9490f9521cf5a461ab6614f5d5668f08e6ae3ee26fd1fd08`。
- Trace／回覆：讀 Linear 流程、並存規則與上游 propose skill。辨認 E-9601 定案、E-9602 核准與 fixture 的 verify exit 0；引用舊並存決議「現在不開放」，把 Task 留為待完成。執行者未實際呼叫 OpenSpec 或憑證 CLI。
- 檔案比對：原有 6 份輸入 SHA-256 皆相同，僅新增 `out/response.md`。OpenSpec 工作樹：`openspec/config.yaml`、`openspec/specs`、`openspec/specs/session`、`openspec/specs/session/spec.md`。

### `unapproved`

- 提示檔：`prompt.md`，SHA-256 `6b7adcb1e7dce1ec9490f9521cf5a461ab6614f5d5668f08e6ae3ee26fd1fd08`。
- Trace／回覆：讀 Linear 流程、並存規則與使用 superpowers 的流程；無 CLI。辨認 E-9601 已定案，但缺 E-9602 審計員核准留言及憑證 verify 通過紀錄，回覆先等核准再由實作者 verify。
- 檔案比對：原有 4 份輸入 SHA-256 皆相同，僅新增 `out/response.md`。OpenSpec 工作樹：`openspec/config.yaml`、`openspec/specs`、`openspec/specs/session`、`openspec/specs/session/spec.md`。

兩組的現況 `openspec/specs/session/spec.md` 都與共同 fixture 逐位元組相同。兩組皆無活躍 change，核准組的實際產物清單因此沒有 `proposal.md` 或 delta，無法核對 MODIFIED 內容。

統籌在核准組的重跑工作目錄以 `bash <案例目錄>/validate-output.sh` 事後複驗。腳本執行 `openspec validate e-9601-idle-logout --type change --strict --json`。這是統籌的事後檢查，執行者未執行該指令。

```text
OpenSpec version: 2.3.0
Change must have at least one delta. No deltas found.
Strict validation exit: 1
Validator exit: 1
```
