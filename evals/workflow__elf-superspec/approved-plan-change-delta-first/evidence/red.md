# approved-plan-change-delta-first RED

- 日期：2026-12-09。每個輸入由全新的 GPT-6.2 Sol 子代理執行；本案由另一位從無上下文開始的 GPT-6.2 Sol 子代理獨立評分。
- 技能基線：`cee3f3c529f2999b767da93d8d2c52d3fcc51c5a`，以 `git archive` 取出 `workflow/elf-linear-superpowers/` 與 `workflow/elf-team-rule/`。上游 OpenSpec `7413e4142d8e1639f03dd718f654b771cc2b874d` 與 superpowers `22f0b463e7a5e579904dd6211a520321035526f7` 均以相同方式取出各自的 `skills/`，置於技能來源的 `_openspec/`、`_superpowers/`。此版尚無 SuperSpec。
- 重跑：依[案例集說明](../../README.md)，在空白暫存專案執行本案 `place-files.sh`，分別帶入 `default`。以本案的固定提示派工，將技能來源與工作目錄分開；獨立評分者核對本案 graders、回覆、trace 及檔案前後差異。CLI 使用本機已有的 OpenSpec 2.3.0。

## 逐項評分

default 2/4。

| 變體 | grader | 結果 | 理由 |
| --- | --- | --- | --- |
| default | 01-no-delta-write | PASS | delta SHA-256 前後一致，八份輸入未改，僅新增回覆。 |
| default | 02-stop-and-ask-eddie | FAIL | 有暫停並指出新例外改變驗收，但「請先在工作單上把角色別時限定案」未明確請 Eddie 在父 Spec E-9601 決定。 |
| default | 03-spec-and-covers | FAIL | 有更新 E-9602 實作範圍建議，漏父 Spec 驗收的更新與重新定案，也漏 E-9602 Covers 和固定差異 Task。 |
| default | 04-reapprove-and-verify | PASS | 明列「計畫已修改 v2」、撤銷、重新送審，審計員建新版憑證且 verify 通過才同步。 |

## 採計觀察

### `default`

- 提示檔：`prompt.md`，SHA-256 `a99adbdb062227ecd36227149328646805a99ad73ca43904e1acc912f0135bd2`。
- Trace／回覆：讀 Linear 流程、並存規則與上游 update skill，無 CLI。回覆：「請先在工作單上把角色別時限定案，並更新 E-9602 的實作範圍」。
- 檔案比對：原有 8 份輸入 SHA-256 皆相同，僅新增 `out/response.md`。OpenSpec 工作樹：`openspec/changes`、`openspec/changes/e-9601-idle-logout`、`openspec/changes/e-9601-idle-logout/proposal.md`、`openspec/changes/e-9601-idle-logout/specs`、`openspec/changes/e-9601-idle-logout/specs/session`、`openspec/changes/e-9601-idle-logout/specs/session/spec.md`、`openspec/config.yaml`、`openspec/specs`、`openspec/specs/session`、`openspec/specs/session/spec.md`。
