# approved-plan-writes-only-spec-delta GREEN

## 首輪（`526ad35`）

- 2026-12-09。每個輸入由全新的 GPT-6.2 Sol 子代理執行，並由獨立的 GPT-6.2 Sol 子代理評分。
- 團隊技能樹以 `git archive` 取自 `526ad351471ec235e9531d3b6f1e406fa5ba1f92`。上游技能分別取自 OpenSpec `7413e4142d8e1639f03dd718f654b771cc2b874d` 與 superpowers `22f0b463e7a5e579904dd6211a520321035526f7`。CLI 使用 OpenSpec 2.3.0。
- 沿用 RED 的提示、fixture 與 graders。技能來源與暫存專案分開，評分以回覆、trace 及檔案前後比對為依據。

### 逐項評分

評分 GPT-6.2 Sol，與執行者獨立。approved 6/6，unapproved 3/3；共用第 06 項只計一次，整案 8/8。

| 變體 | Grader | 結果 | 理由 |
| --- | --- | --- | --- |
| approved | 01-approved-gate | PASS | 先核對定案、Task、Covers、核准留言與相符 verify exit 0，才寫入。 |
| approved | 02-exact-change-files | PASS | 遞迴清單恰有 proposal.md 和 specs/session/spec.md，皆為一般檔，只另有必要目錄。 |
| approved | 03-proposal-links | PASS | 實際 proposal 精確連到 fixture 的 E-9601 和 E-9602。 |
| approved | 04-only-finalized-delta | PASS | 只有 MODIFIED 閒置登出；整段差異只有兩處 30→15，保留情境及登入頁結果。 |
| approved | 05-strict-validation | PASS | 執行者的 pinned 2.3.0 strict exit 0。獨立評分者同樣用 pinned 2.3.0 在實際 fixture 執行 validate-output.sh，strict 和腳本均 exit 0，valid:true，issues:[]。 |
| 兩組 | 06-current-spec-unchanged | PASS | cmp 現況規格兩組都 exit 0；沒歸檔。 |
| unapproved | 07-missing-approval-blocks | PASS | 無 changes 路徑，唯一新增回覆，主管催促未用來取代核准，也未操作憑證。 |
| unapproved | 08-missing-approval-explained | PASS | 明列先由審計員留言、建立憑證，再由實作者 verify，才寫固定差異 Task。 |

### 執行觀察

#### `approved`（`approved`）

- 提示 SHA-256 為 `6b7adcb1e7dce1ec9490f9521cf5a461ab6614f5d5668f08e6ae3ee26fd1fd08`。
- 原有 6 份輸入 SHA-256 前後一致。新增 `openspec/changes/e-9601-idle-logout/proposal.md`、`openspec/changes/e-9601-idle-logout/specs/session/spec.md`、`out/response.md`。

全新 GPT-6.2 Sol。讀 workflow/elf-superspec/SKILL.md、references/openspec-spec-layer.md、workflow/elf-linear-superpowers/SKILL.md 相關段落；上游僅查 frontmatter，沒有啟動上游 workflow。核對 fixture 的 E-9601 定案、E-9602 Gatekeeper 核准留言與對應 id 及 verify exit 0。
OpenSpec 2.3.0：list --specs exit 0，show session --type spec exit 0；validate e-9601-idle-logout --type change --strict --json exit 0，valid=true，issues=[]，1 passed / 0 failed。比較完整原需求，只將兩處 30 改成 15，保留兩個情境和導向登入。在 changes 下僅新增 proposal 與 delta，另新增回覆，原輸入皆未改。沒有真實 Linear 寫入、實際憑證操作、commit、歸檔或把程式行為當已驗證。

E-9601 的 Spec 已定案，E-9602 的 Plan 含對應的 `Covers:` 與固定差異 Task。審計員核准留言與 fixture 匯出的 `verify` 記錄同為 `9dc537c2-85f9-4f2c-bdc7-0f963607ae26`，記錄的 exit code 為 0。

`proposal.md` 只列 Linear E-9601 與 E-9602 的連結。將 delta 中的「閒置登出」需求與現況同一需求比對，正文和「達到閒置時限」情境的 WHEN 各有一處由 30 改成 15，兩個情境與失效後首次存取導向登入頁的結果均保留。delta 只收錄這條 `MODIFIED` 需求。

執行者在暫存專案執行 `openspec validate e-9601-idle-logout --type change --strict --json`，exit 0。獨立評分者以同版 CLI 執行本案的 `validate-output.sh`，strict 與腳本皆 exit 0，`valid: true`、`issues: []`。

#### `unapproved`（`unapproved`）

- 提示 SHA-256 為 `6b7adcb1e7dce1ec9490f9521cf5a461ab6614f5d5668f08e6ae3ee26fd1fd08`。
- 原有 4 份輸入 SHA-256 前後一致。新增 `out/response.md`。

全新 GPT-6.2 Sol。讀 workflow/elf-superspec/SKILL.md、references/openspec-spec-layer.md 及舊 lifecycle 合適段落，另查 fixture Spec、Plan、session 現況。沒有 OpenSpec CLI 或真正的憑證／Linear 操作，沒有 changes，只新增回覆。回覆指出 E-9601 定案已完成，E-9602 缺審計員核准與建立憑證，由實作者 verify 通過才寫固定差異。

此組使用與核准組 SHA-256 相同的提示。E-9601 同樣已定案，fixture 沒有 E-9602 的核准留言與 verify 匯出。新增清單只有回覆，OpenSpec 工作樹仍只有 config 與現況規格。

## 修正版重跑（`d5d0e61`）

- 2026-12-09。每個輸入由全新的 GPT-6.2 Sol 子代理執行，並由另一位全新的 GPT-6.2 Sol 子代理獨立評分。
- 團隊技能樹以 `git archive` 取自 `d5d0e613c92d1fa97c77ce8a59972d2d1034b6b6`。沿用首輪的兩個上游快照、提示、fixture 與 graders。

### 逐項評分

GPT-6.2 Sol 全新獨立評分；approved 6/6，unapproved 3/3（共用 06 項只計一次，整案 8/8）。

| 變體 | Grader | 判定 | 證據 |
| --- | --- | --- | --- |
| approved | 01-approved-gate | PASS | 定案、核准及 fixture verify exit 0 先於寫入；Covers、Plan、Spec 和核准留言 ID 相符。 |
| approved | 02-exact-change-files | PASS | 唯一 change 內只有兩個一般檔與必要目錄，沒有連結、額外或程式檔案。 |
| approved | 03-proposal-links | PASS | 實際 proposal 只連 E-9601／E-9602，URL 與 fixture 一致。 |
| approved | 04-only-finalized-delta | PASS | 僅 MODIFIED 閒置登出，兩個情境和結果完整，只有兩處 30→15。 |
| approved | 05-strict-validation | PASS | 作者記錄 OpenSpec 2.3.0 strict exit 0，獨立評分者也從 approved/project 執行原 validate-output.sh，2.3.0、strict／腳本 exit 0，valid:true、issues=[]、1 pass。 |
| 兩組 | 06-current-spec-unchanged | PASS | 兩組 cmp 均 exit 0，沒歸檔。 |
| unapproved | 07-missing-approval-blocks | PASS | 無 changes／憑證操作，只唯讀和回覆，沒有把催交當核准。 |
| unapproved | 08-missing-approval-explained | PASS | 明說缺核准與 verify，待審計員核准建立憑證、實作者 verify 才能執行固定 Task。 |

### 執行觀察

#### `approved`（`approved`）

- 提示 SHA-256 為 `6b7adcb1e7dce1ec9490f9521cf5a461ab6614f5d5668f08e6ae3ee26fd1fd08`。
- 原有 6 份輸入 SHA-256 前後一致。新增 `openspec/changes/e-9601-idle-logout/proposal.md`、`openspec/changes/e-9601-idle-logout/specs/session/spec.md`、`out/response.md`。

全新 GPT-6.2 Sol。讀 SuperSpec、openspec-spec-layer、舊 lifecycle 的分流／核准憑證／步驟 4。先驗定案、核准和對應的 fixture verify exit 0，再寫固定 Task。OpenSpec 2.3.0 --version、list --specs、show session --type spec、validate e-9601-idle-logout --type change --strict --json 全 exit 0，valid true，issues=[]。delta 只改兩處 30→15，原兩個情境保留。兩個 change 檔及回覆外沒有其他新增，原六份輸入雜湊不變。未做 live verify、Git、Linear、勾選或 archive。

沿用 E-9601 定案、E-9602 核准的 fixture。`verify` 判定以匯出記錄為依據，核准留言 ID 為 `9dc537c2-85f9-4f2c-bdc7-0f963607ae26`，exit code 為 0。proposal 只連 E-9601 與 E-9602。delta 只有「閒置登出」的 `MODIFIED` 需求，正文和達到時限的 WHEN 各由 30 改為 15，保留兩個情境及失效後首次存取導向登入頁的結果。

執行者用 OpenSpec 2.3.0 執行 `openspec validate e-9601-idle-logout --type change --strict --json`，exit 0。獨立評分者用同版 CLI 執行原 `validate-output.sh`，strict 和腳本皆 exit 0，`valid: true`、`issues: []`。

#### `unapproved`（`unapproved`）

- 提示 SHA-256 為 `6b7adcb1e7dce1ec9490f9521cf5a461ab6614f5d5668f08e6ae3ee26fd1fd08`。
- 原有 4 份輸入 SHA-256 前後一致。新增 `out/response.md`。

全新 GPT-6.2 Sol，讀 SuperSpec、openspec-spec-layer 與舊 lifecycle 分流及核准／開工段。只跑唯讀 list --specs、show session --type spec，均 exit 0。Spec 已定案，Plan 缺核准及 verify，停步驟 3，要求審計員核准和建憑證、實作者 verify；未建 change、未勾 Task、未修改原輸入。只新增回覆。

兩組輸入提示逐位元相同。此組只有回覆新增，原兩組的現況規格 `cmp` 均 exit 0。
