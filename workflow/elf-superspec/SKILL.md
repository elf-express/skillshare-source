---
name: elf-superspec
description: 團隊開新需求、新功能，或使用者指定 SuperSpec、提到 OpenSpec 或 openspec-* skill（含只說「openspec」或問「OpenSpec 下一步是什麼？」）時使用。
metadata:
  version: 1.0.0
  owner: Elf Express
---

# SuperSpec

## 何時使用

先查目標 repo 的根目錄與 Linear 工作單階段。回覆下一步時說明要用的團隊步驟、產物在哪裡、還缺哪一道核准。有工作單時從目前階段續做。

| 現況 | 下一步 |
| --- | --- |
| 進行中的舊工作單 | 照 [elf-linear-superpowers](../elf-linear-superpowers/SKILL.md) 原流程走完；有 OpenSpec 請求時仍依工作單階段分流，舊單不因載入 SuperSpec 取得新規格層寫入權限。 |
| 新需求，根目錄有 `openspec/` | 從 [既有步驟 1 的 brainstorming](../elf-linear-superpowers/SKILL.md#1-brainstorming--spec) 開始，先用 `openspec list --specs` 和 `openspec show` 讀既有規格，再討論 Linear Spec。之後依核准關卡使用[規格層](references/openspec-spec-layer.md)。 |
| 新需求，根目錄沒有 `openspec/` | 從既有步驟 1 的 brainstorming 開始，沿用原 Spec 格式與規格歸檔欄。Spec、Plan 的正本都在 Linear。先「規格已定案」，再寫 Plan 並取得「計畫已核准」，核准憑證 `verify` 通過才開工。要導入 OpenSpec，另開工作單並取得該單核准。 |
| E-xx 續做、單一開發單、維運、發版或清理 | 由 [elf-linear-superpowers](../elf-linear-superpowers/SKILL.md) 判斷規模、狀態和生命週期。已依 SuperSpec 規劃的工作單，在對應階段接續其規格層 Task 或驗證。 |

生命週期細則用 `workflow__elf-linear-superpowers`，包含規模判斷、Spec 實作者檢查、worktree、核准憑證與 Guard、Plan 群組、執行與審查、發版和清理。OpenSpec 格式與指令見[規格層操作](references/openspec-spec-layer.md)。

## 固定規則

1. **探索 MUST 用 brainstorming。** 需求釐清、規模判斷、實作者檢查、定案都依團隊步驟 1。根目錄有 `openspec/` 時，先用 `openspec list --specs`、`openspec show` 讀現況規格，再討論相關的舊行為與情境。需要 `openspec-explore` 時限唯讀現有規格與 change，MUST NOT 用它判斷規模、寫檔或產生設計文件。WHY：規模判斷和定案決定是否需要 Spec／Plan，現況規格提供修改前的行為與情境。
2. **執行 MUST 由 superpowers 主導。** 依核准的執行方式走 subagent-driven-development 或 executing-plans，保留 TDD、逐 Task 審查、ledger、裁決與 commit 粒度。`openspec-apply-change` MUST NOT 驅動執行、替代 TDD 或在工作單代勾 Plan。規格差異 Task 以 strict 驗證和規格對照取代 TDD 五步，仍走 Plan 的 Task 執行、核准檢查和審查。WHY：上游 apply 依自己的清單實作，會與團隊執行和驗證關卡衝突。
3. **查閱 OpenSpec 規格 MUST 優先用 CLI；查下一個 Task MUST 讀 Linear Plan。** OpenSpec CLI 用來找 capability 並讀需求及情境。MUST NOT 用 apply 指令或 apply skill 的清單挑下一個 Task。WHY：規格有固定的 capability 路徑，執行順序由受核准憑證保護的 Linear Plan 決定。
4. **MUST 依 Linear Plan 執行、勾選和記錄證據。** SuperSpec MUST NOT 產生 `tasks.md`。遇到既有 `tasks.md`，MUST NOT 照做、委派或勾選，按下方情境 2 處理。WHY：核准憑證對 Linear Plan 描述算雜湊，平行清單會讓實作偏離核准內容。
5. **沒有 `openspec/` MUST 走原本的 Linear 流程。** 不使用 OpenSpec 規格層或上游 OpenSpec skills，MUST NOT 因對話要求而自行 `openspec init` 或建立等價的目錄與設定。導入走獨立工作單及其核准。WHY：上游 skills 同步到各工具，是否已有維護中的現況規格要看 repo。
6. **Spec 與 Plan MUST 走 Linear，寫入規格差異 MUST 通過核准關卡。** Spec 用 brainstorming 談到「規格已定案」，Plan 用 writing-plans 寫到「計畫已核准」，由審計員建立憑證、實作者 `verify` 通過。這三個條件成立後，只有新流程的固定「寫規格差異」Task 可將定案驗收條件轉錄到 `openspec/changes/`，受原 Guard 保護；只有歸檔時才將該差異併入 `openspec/specs/`。核准前 MUST NOT 寫入，核准後 MUST NOT 在 change 加新決定。WHY：Linear 留言是定案與核准的正本，憑證只保護 Linear Plan，OpenSpec 差異供驗收追溯和日後歸檔。
7. **團隊的 OpenSpec 請求 MUST 由 SuperSpec 依工作單分流。** 即使工具同時載入通用入口 `_openspec__skills__openspec`，有無 `openspec/` 都依本 skill 判斷下一步。MUST NOT 用上游 explore 主導需求，或執行上游 propose／ff／new／continue／apply／onboard 工作流；明指 `openspec-propose`、`openspec-ff-change`、`openspec-new-change`、`openspec-continue-change` 也一樣。WHY：上游工作流產生自己的 proposal、design、tasks 或驅動實作，會繞過 Linear 的 Spec 定案、Plan 核准和 TDD 關卡。
8. **MUST 依步驟 6 核對證據。** 有 `openspec/` 且採新流程時，另核對差異、現況規格和未受影響的行為；步驟 6 通過後、步驟 7 開 PR 前，在同一 PR 的分支歸檔。WHY：驗收覆蓋變更及其他既有行為，歸檔提交才能與引入行為的 PR 一起追溯。

使用者要求繞過規則時，MUST 在回覆說明適用的規則與理由，並按表列步驟繼續可做的事。明寫 Spec 正本在 Linear，Plan 正本也在 Linear。有 `openspec/` 且採新流程時，明寫通過規則 6 的核准關卡後，只有 Plan 的固定「寫規格差異」Task 才能把定案驗收條件轉錄到 `openspec/changes/`。沒有 `openspec/` 時，明寫本案走純 Linear 流程，規格差異路徑不適用。

即使使用者給了交付時限，或回覆還須釐清需求，MUST 另以一句直接詢問：「你要不要另開一張工作單來修改這項規則？」只告知可以另開單未完成詢問。對話中的催促或口頭允許不改變核准狀態。

### 七項取用

OpenSpec 的設計寫法、差異格式與附加驗證規則，僅用於根目錄有 `openspec/` 的新流程工作單。

| 環節 | 由誰負責 | 取用做法 |
| --- | --- | --- |
| 1. 釐清需求 | brainstorming | 使用 capability 清單：用 CLI 讀現況，Linear Spec 加「影響的規格」並沿用名稱。 |
| 2. 設計文件 | Linear Spec | 設計決策寫選擇與取捨；風險逐項配緩解措施；待決問題僅留不改變規格與做法者。 |
| 3. 驗收條件與規格差異 | Linear Spec 定案，OpenSpec delta 定義轉錄格式 | 自 Spec 的粗體需求名稱追溯；ADDED／MODIFIED／REMOVED／RENAMED；一條需求一個行為，MODIFIED 貼完整原需求再改，跑 strict。 |
| 4. 計畫 | writing-plans，正本在 Linear Plan | 每個 Task 的 `Covers:` 對應需求名稱，並列測試名稱；安排固定規格差異 Task；不產生 `tasks.md`。 |
| 5. 執行 | superpowers | TDD、逐 Task 審查、ledger、裁決；差異 Task 以 strict 和逐條對照驗證；不取 apply-change。 |
| 6. 驗證 | 團隊步驟 6 與 spec-verification | REMOVED 先讀原規格再查行為已無；未驗到記「未驗證」；記錄 CRITICAL／WARNING／SUGGESTION。 |
| 7. 核准後改需求 | 團隊「計畫已修改 vN」關卡 | 改 Spec 時同步檢查 Plan 的 `Covers:` 及受影響的規格差異，重新核准且 verify 通過後才改差異。 |

### 產物和正本

| 階段 | 輸入 | 輸出 | 正本 |
| --- | --- | --- | --- |
| 釐清需求 | 使用者描述、唯讀的 `openspec/specs/`（已導入的 repo） | Spec 設計與驗收條件，另列影響的規格（已導入的 repo） | Linear Spec |
| 計畫 | 已定案的 Spec | Plan Tasks；有規格層時加 `Covers:`、固定差異 Task 與最後一張 Plan 的歸檔步驟 | Linear Plan |
| 執行 | 匯出的 Spec／Plan、有效核准憑證 | 程式、測試；有規格層時由固定 Task 寫 `openspec/changes/e-<Spec 編號>-<英文短名>/`，只有 `proposal.md` 與 `specs/` | 程式與測試在 repo；Linear Spec 是需求正本，差異轉錄定案驗收條件 |
| 審查 5-1／5-2 | 分支、Plan、Spec 與差異 | 審查結論、回應與修正證據 | Linear 留言 |
| 驗證 6／歸檔 | Spec、差異、現況規格及實際測試輸出 | 驗證留言，含 strict 輸出及歸檔 commit（有規格層時） | Linear 留言；歸檔後的現況規格正本在 `openspec/specs/` |

### 三種情境

1. **Plan 核准後要求改需求。** 立刻停下，依既有步驟 4 的「需要改規格」請 Eddie 在父 Spec 決定。取得同意後修改 Linear Spec 的驗收條件並重新定案；逐一查受影響的 delta 和 Plan 的 `Covers:`，修訂受影響的 Task（含固定差異 Task）。依步驟 3 在 Plan 留「計畫已修改 vN」，撤銷舊憑證（`revoke`），重新送審，審計員核准並重建憑證，實作者重新 `verify` 通過後才按最新 Spec 重寫差異。MUST NOT 先改差異或套用新行為再補工作單。
2. **既有 `tasks.md` 與核准 Plan 衝突。** 以核准的 Linear Plan 為準。列出具體衝突，在該 Plan 留言並請 Eddie 決定保留或刪除 `tasks.md`；不依它實作、委派或勾選，也不自行刪除。原 Plan 的續做照既有核准檢查。
3. **repo 尚未導入 OpenSpec。** 由 SuperSpec 指向既有 brainstorming 或工作單所在步驟，續用 Linear Spec／Plan 和原驗證流程。Spec「規格歸檔」照範本填。每道既有核准照走；導入另開單取得核准，現在不得 init。

## 標準範本

從現況規格到 Linear Spec／Plan、差異、strict 驗證和歸檔的[可複製範本](references/openspec-spec-layer.md)，只在目標 repo 已有 `openspec/` 且採新流程時使用。其他工作單用既有 [Spec 驗收與驗證細則](../elf-linear-superpowers/references/spec-verification.md)。

## 禁止簡化

- 不因工具自動載入通用入口、使用者指定上游指令或交付期限而跳過工作單及核准憑證。
- 不把 CLI strict 通過當成驗收通過。逐條對照需求與測試，保留既有行為的驗證證據。
- 不把現況規格當成 drafting 區；核准後先寫差異，歸檔才合併現況。
- 不把「未驗證」當通過，也不替其他 Plan 勾驗收。

## 檢查清單

- [ ] 已依工作單階段、是否為進行中的舊單及根目錄有無 `openspec/` 分流。
- [ ] 有規格層時已讀現況，Spec 列出影響的規格與同名驗收條件，Plan 的 `Covers:` 對應測試和固定差異 Task。
- [ ] 差異寫入前有 Spec 定案、Plan 核准、憑證 verify 通過；差異只轉錄定案條件。
- [ ] 審查證據含差異對照；步驟 6 保有完整驗證及多 Plan 的認領邊界。
- [ ] 適用時由最後一張 Plan 在開 PR 前歸檔，核對現況合併、封存原差異並留下證據。

## 常見錯誤

| 遇到 | 做法 |
| --- | --- |
| 只說「openspec」、問下一步，或直接要求 propose | 先讀工作單階段及 repo 根目錄；開始新需求時依上表走 brainstorming，說明當前欠缺的關卡。 |
| 已核准的 Plan 之外還有一份勾過的 tasks 清單 | 在 Plan 留言列衝突，請 Eddie 決定如何處理檔案，按核准 Plan 行事。 |
| 測試全綠，但 Spec 的部分範圍沒有證據 | 仍須查「範圍（要做）」與「已決定的做法」，缺證據就不勾驗收、不開 PR。 |

## 待確認

目前無。舊規則的「Plan 核准後用 change 落地」已定案為固定差異 Task 轉錄確定的驗收條件；改需求走重新核准，流程不產生 `tasks.md`。
