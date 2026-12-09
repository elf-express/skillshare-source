# OpenSpec 規格層

本頁用於目標 repo 根目錄已有 `openspec/`，且工作單採用 [SuperSpec](../SKILL.md) 新流程時。使用預設 `spec-driven` schema；下列流程直接讀寫規格，無需使用上游的工作流指令來產生產物。

## 安裝 OpenSpec CLI

從 `stack/elf-stack/SKILL.md`（`stack__elf-stack`）第 3.1 節版本表取 OpenSpec CLI 的完整版本。把下列安裝指令中的 `<elf-stack 版本>` 換成該值，並確認輸出的版本與表列相符。

```sh
npm install -g @fission-ai/openspec@<elf-stack 版本>
openspec --version
```

## 步驟 1：讀現況，寫 Linear Spec

brainstorming 開始先從 repo 根目錄讀規格。第二個指令的 `session` 換成清單列出的相關 capability，讀完整需求與情境。

```bash
openspec list --specs
openspec show session --type spec
```

把相關既有行為與情境帶進討論，修改或移除以現況規格為基準。沿用現有 capability 名稱；新增 capability 用描述系統行為的 kebab-case 名稱，在 Linear Spec 一併定案此 capability 的用途，供首次歸檔的現況規格使用。Linear Spec 增「影響的規格」，標示每個 capability 的變更範圍。設計決策寫採用方案及捨棄其他方案的理由，每項風險寫出對應的緩解措施。待決問題只留不影響規格與做法的項目，會改變行為或做法的問題須在定案前處理。

完整 Spec 保留新增／修改／移除三組標題，空組寫「無」，移除列原因與遷移方式；沿用既有情境格式和 Plan 歸屬標註。各條用 `- [ ] **<需求名稱>**：…`，粗體名稱作為 delta 的 `### Requirement:` 標題與 Plan Task 的 `Covers:`。新增／修改寫應有行為，修改另記舊行為及保留的情境；移除寫原行為與移除後可驗證的結果。若只更名，在「修改」一組以新名稱作追溯鍵，並記原名稱。下方僅節錄「影響的規格」與驗收條件的「修改」組。

```markdown
## 影響的規格

- `session`：修改閒置登出，沿用既有 capability。

## 驗收條件

### 修改

- [ ] **閒置登出**：目前閒置 30 分鐘後工作階段失效。這次改為 15 分鐘，保留失效後首次存取受保護頁面導向登入頁的行為。
  - 情境：使用者處於有效工作階段 → 持續閒置 15 分鐘後首次開啟受保護頁面 → 工作階段已失效，瀏覽器導向登入頁。
```

## 步驟 3：寫 Linear Plan

以已定案的 Spec 寫 Plan。在每個 Task 列 `Covers:`，逐項使用 Spec 粗體需求名稱。列出可在測試輸出找到的英文測試名稱，測試名稱本身不必重複需求名稱。規格差異 Task 引用對應的行為測試名稱，並另列自己的 strict 與逐條對照證據。

安排固定「寫規格差異」Task，寫清楚產物路徑及逐條對照方式。它只處理規格檔，不寫程式、不走 TDD 五步；程式 Task 走團隊原執行方式。最後一張適用 Plan 寫入步驟 6 通過後、開同一 PR 前歸檔的步驟。下方為 Plan 節錄；完整程式 Task 仍須列出既有 TDD 五步。

```markdown
## Task 1：調整閒置登出

**Covers:** 閒置登出
**測試:** `expires_session_after_fifteen_idle_minutes`、`redirects_expired_session_to_login`
- [ ] 步驟 1.1：寫 `expires_session_after_fifteen_idle_minutes` 與 `redirects_expired_session_to_login`，分別檢查閒置期限與失效後首次存取的導向。
- [ ] 步驟 1.2：執行這兩個測試，確認尚未符合定案行為的斷言確實失敗；保留已符合的導向測試作為回歸證據。
- [ ] 步驟 1.3：做通過測試所需的最小實作，把閒置期限改為 15 分鐘，保留既有的失效後導向。
- [ ] 步驟 1.4：重跑這兩個測試，讀取輸出確認都通過。
- [ ] 步驟 1.5：依既有步驟 4 重新確認核准憑證通過，再提交此 Task 的程式與測試。

## Task 2：寫規格差異

**Covers:** 閒置登出
**對應行為測試:** `expires_session_after_fifteen_idle_minutes`、`redirects_expired_session_to_login`（Task 1）
**檔案:** `openspec/changes/e-<Spec 編號>-idle-logout/proposal.md`、`openspec/changes/e-<Spec 編號>-idle-logout/specs/session/spec.md`
- [ ] 步驟 2.1：檢查規格定案、Plan 核准和憑證 verify；只轉錄已定案的驗收條件。
- [ ] 步驟 2.2：執行 change strict 驗證，與 Spec 驗收條件和現況需求逐條對照，將輸出與結論記入 Plan。

## 驗證與歸檔

- [ ] 步驟 6 通過後，由最後一張適用 Plan 在開同一 PR 前歸檔，核對現況規格與封存內容並記錄歸檔 commit。
```

## 步驟 4：執行固定規格差異 Task

1. 從已定案的 Linear Spec 取驗收條件，確認對應的 Linear Plan 有有效的「計畫已核准」留言，且實作者已依 [既有步驟 4](../../elf-linear-superpowers/SKILL.md#4-執行--plan) 驗證憑證通過。欠缺任何一項就停在寫入前，指出缺哪一項，由既有關卡的負責人處理。Task 開始前及完成準備 commit 或勾選前，依原規則重讀 Plan 與留言並執行 `verify`。
2. 每份 Spec 用一個 change，名為 `e-<Spec 編號>-<英文短名>`。只寫 `proposal.md` 與 `specs/<capability>/spec.md`。proposal 只用 Markdown 連結指回該 Linear Spec 與對應的 Linear Plan。保留現況 `openspec/specs/` 到歸檔時由 CLI 更新。

```markdown
- [Linear Spec E-9601](https://linear.app/elf-express/issue/E-9601)
- [Linear Plan E-9602](https://linear.app/elf-express/issue/E-9602)
```

3. 按已定案的條件選用下列段落；沒有對應條件的段落省略。同一個需求寫一個行為。需求與情境內文用繁中，標頭保留英文關鍵字；ADDED／MODIFIED 的需求內文用空格分隔英文 `MUST` 或 `SHALL`，至少一個 `#### Scenario:` 下列出 WHEN／THEN。全新 capability 的 delta 可用 `## Purpose` 轉錄 Spec 已定案的用途，供歸檔建立現況規格；既有 capability 的 delta 省略此段。

| 操作 | 轉錄方式 |
| --- | --- |
| `## ADDED Requirements` | 每項用 `### Requirement: <需求名稱>`，寫新的定案行為與情境。 |
| `## MODIFIED Requirements` | 從現況規格貼上整條原需求，含所有既有情境，只改 Spec 定案的內容，保留其餘文字和情境。 |
| `## REMOVED Requirements` | 先讀原規格，按原需求名稱用 `### Requirement: <需求名稱>` 指定將移除的需求，並用 `**Reason**:`、`**Migration**:` 轉錄 Linear Spec 已定案的原因與遷移方式。任一欄缺少定案內容時，依既有規格定案流程回 Linear Spec 釐清；驗證時用舊情境確認行為已無。 |
| `## RENAMED Requirements` | 用 `FROM:`／`TO:` 配對，值為舊／新 `### Requirement:` 標題。若同時改行為，另在 MODIFIED 用新名稱寫完整需求。 |

以範本的「閒置登出」為例，下列是該 Task 的差異。若現況規格還有其他同一需求的情境，也須完整帶入。

```markdown
## MODIFIED Requirements

### Requirement: 閒置登出

系統 MUST 在使用者持續閒置達 15 分鐘時讓工作階段失效。

#### Scenario: 閒置達到期限

- **WHEN** 使用者持續閒置 15 分鐘
- **THEN** 工作階段失效

#### Scenario: 失效後首次開啟受保護頁面

- **WHEN** 使用者在工作階段失效後首次開啟受保護頁面
- **THEN** 瀏覽器導向登入頁
```

以下是其他操作的格式。有定案條件才使用相應段落，範例中的其他需求不屬於上面的修改。

```markdown
## ADDED Requirements

### Requirement: 主動登出

系統 SHALL 在使用者選擇登出時讓工作階段失效。

#### Scenario: 使用者選擇登出

- **WHEN** 使用者選擇登出
- **THEN** 工作階段失效

## REMOVED Requirements

### Requirement: 訪客工作階段

**Reason**: 訪客模式已停用。
**Migration**: 原訪客改用已登入的工作階段。

## RENAMED Requirements

- FROM: `### Requirement: 工作階段續期`
- TO: `### Requirement: 延長工作階段`
```

4. 從目標 repo 根目錄執行 strict 驗證，把變更名稱換成該 Spec 的 change。

```bash
change_id=e-9601-idle-logout
openspec validate "$change_id" --type change --strict --json
```

5. exit 0 後逐條與 Linear Spec 已定案的驗收條件對照。核對同名需求、完整 MODIFIED 原文及情境、REMOVED 的原需求及 `**Reason**:`、`**Migration**:` 是否逐項對應已定案的原因與遷移方式，以及每個差異是否都有已定案條件；核對 change 的檔案清單只有 proposal 與對應的 delta。將命令、exit code、輸出和對照結果記入 Plan、按既有流程完成 Task。若發現應改規格，回 SuperSpec 的「Plan 核准後要求改需求」情境。

## 步驟 5-1、5-2 與 6：審查和驗證

- 步驟 5-1 審查包附 Spec、Plan 與差異，請審查者逐條核對差異與已定案驗收條件，連同既有品質審查一併記錄。步驟 5-2 依團隊規則處理。
- 步驟 6 先按 [spec-verification](../../elf-linear-superpowers/references/spec-verification.md) 和 [既有步驟 6](../../elf-linear-superpowers/SKILL.md) 跑完整驗證，另外重跑上面的 change strict 驗證。逐條用「Spec 需求名稱 → delta → Plan 的 Covers → 測試輸出 → 審查結論」核對，並確認現況規格的其他行為未受影響。REMOVED 先讀舊規格與情境，再用證據確認該行為已無。
- OpenSpec 規格對照結果依影響記在 Linear Plan：CRITICAL（缺定案行為、與定案矛盾或破壞既有行為）、WARNING（需查清的風險或證據不足）、SUGGESTION（可改善且不影響驗收）。沒驗到的項目另明列「未驗證」與欠缺的證據，不能算通過。既有完整性／正確性／一致性關卡仍適用，未通過就不勾驗收、不開 PR；多 Plan 只勾自己認領的項目，最後一張再驗整份 Spec。
- 留言附執行命令、實際輸出、exit code、通過／失敗數、逐條對照與三級發現。若某級無發現可寫「無」。

## 步驟 6 通過後、步驟 7 開 PR 前：歸檔

1. 由最後一張適用 Plan（群組按疊加順序）在同一 PR 的分支執行歸檔。先確認上述「合進 dev 前」的步驟 6 證據完成、有效核准涵蓋此步驟，並保留歸檔前的現況與差異供對照。
2. 從 repo 根目錄執行：

   ```bash
   change_id=e-9601-idle-logout
   openspec archive "$change_id" --yes
   ```

   只含 Linear 連結的 proposal 在預設 schema 下會出現缺 `## Why`、`## What Changes` 的非阻擋警告，沒有 `tasks.md` 時會回報 `Task status: No tasks`。保存輸出，依實際退出碼及下列檔案核對判斷是否成功。不補 proposal 說明或 tasks，也不使用 `--no-validate` 或 `--skip-specs`。
3. 檢查活躍 change 已移出，`openspec/changes/archive/` 保留原 proposal 及差異，`openspec/specs/` 合併了定案的新增、修改、移除或更名，其他未改需求及情境仍完整。把命令、退出碼、歸檔路徑與合併對照寫到 Plan，提交歸檔並記錄 commit SHA。歸檔證據齊全才循既有步驟 7 開同一 PR。
