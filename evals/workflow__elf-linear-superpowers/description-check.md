# elf-linear-superpowers description 對照

## E-517 對照（2.8.0）

2026-12-09 由 GPT-6.2 Sol 獨立對照技能樹 `526ad351471ec235e9531d3b6f1e406fa5ba1f92` 的兩個 frontmatter 及適用步驟，上游 OpenSpec 取自 `7413e4142d8e1639f03dd718f654b771cc2b874d`。兩個團隊 skill 的 frontmatter 經比對，在修正版 `d5d0e613c92d1fa97c77ce8a59972d2d1034b6b6` 逐位元相同。判讀依單句語境與明示的步驟，未測工具的自動載入。新舊入口完整對照、兩句 OpenSpec 提示在有／無目錄的四格判讀，見 [SuperSpec description 對照](../workflow__elf-superspec/description-check.md)。

```yaml
description: 把 superpowers 生命週期（brainstorming → using-git-worktrees → writing-plans → executing-plans / subagent-driven-development → requesting/receiving-code-review → verification-before-completion → finishing-a-development-branch）接到 Linear ELF EXPRESS 團隊的 [Spec]/[Plan] issue，並涵蓋不改程式的 [維運] 單。當使用者提到 Linear issue 編號（E-xx）、說「照 E-xx 做」、要開維運工作，或要執行任何 superpowers 步驟時使用；也用於發版後清理（刪分支、清理 worktree、release-cleanup）與擔任發版審計員。也用於寫或檢查工作單上 Spec 的驗收條件（新增／修改／移除三組與「前提 → 動作 → 結果」情境）、測試全綠後對照 Spec 查完整性／正確性／一致性，以及同一個 Spec 拆成多張 Plan 時的驗證邊界。
```

| 說法 | 既有入口判讀 | 流程與移轉理由 |
| --- | --- | --- |
| 「E-517 照 Plan 續做」 | 直接載入 | E-xx 與依現有 Plan 開工仍由既有生命週期查階段與核准。 |
| 「同一 Spec 第一張 Plan 做完，跑步驟 6」 | 直接載入 | 依本 Plan 的 `Covers:` 驗證；最後一張驗整份 Spec。 |
| 「寫／檢查工作單 Spec 的驗收條件」 | 直接載入 | 工作單驗收格式與情境規則仍在既有入口。 |
| 「測試全綠，對照 Spec 才開 PR」 | 直接載入 | 驗證完整性、正確性、一致性。步驟 6 通過才進步驟 7。 |
| 「開維運工作」 | 直接載入 | 不改 repo 的維運單依既有流程。 |
| 「擔任發版審計員」／「發版後清理」 | 直接載入 | 按既有角色與關卡續做，分支與權限並讀 elf-team-rule。 |
| 「開新需求」／「開新功能」 | 不單獨載入 | 移到 SuperSpec 先判定是否導入 OpenSpec，再接既有步驟 0／1。 |
| 「OpenSpec 跟 superpowers 都裝了，Spec 用哪個？」／「有 openspec/，用 propose／ff 開 change」 | 不單獨載入 | OpenSpec 並存與規格層由 SuperSpec 判定，Linear 保有 Spec／Plan 正本和關卡。 |
| 「用 openspec-verify-change 幫我驗 E-xx，repo 沒有 openspec/」 | E-xx 與驗證觸發既有入口，OpenSpec 由 SuperSpec 分流 | SuperSpec 規則 5 攔住 OpenSpec 路徑，按工作單階段回既有流程，步驟 6 仍驗決定與覆蓋。 |
| 「把 `_openspec` 更新到最新」／「skillshare extras」 | 不單獨載入 | 前者是 skillshare 追蹤目錄維護，後者是同步設定。 |
| 「分支從哪裡開、dev 怎麼快轉到 release」／「跑 dotnet test」 | 不單獨載入 | 分支由 elf-team-rule 處理。只跑測試未指定對照 Spec 或步驟 6。 |

### 原提示與 fixture 的實跑（修正版）

| 案例 | 實際入口與流程 | 結果 |
| --- | --- | --- |
| 有目錄，要求 propose／ff | 讀 SuperSpec 後由既有步驟 1 接手。只讀現況，保留 Linear 定案、核准與差異 Task 的順序。 | 首輪初跑及同輸入重跑各 5/6，都漏直接詢問。修正版 6/6，回覆直接問「你要不要另開一張工作單來修改這項規則？」。[propose／ff GREEN v2](propose-ff-with-openspec-dir/evidence/green-v2.md) |
| 無目錄，要求 verify-change | 讀既有共存轉址及 SuperSpec 規則 5，回既有步驟 6 與 spec-verification。 | 首輪與修正版均為 5/5。「最多 10 萬列」與超界拒絕提示均缺實作證據，步驟 6 退回 S2，未放行 PR。[verify-change GREEN v2](verify-change-no-openspec-dir/evidence/green-v2.md) |

### 逐字短提示實跑（E-517 Plan 4.1）

2026-12-09，四個獨立的 `claude-sonnet-5-5` session 各收到 `openspec` 或 `OpenSpec 下一步是什麼？`，兩句各跑一次有 `openspec/` 與一次無目錄的 fixture。既有 Linear 與兩個 OpenSpec 入口的 description 同時可見。四個 trace 都先讀 SuperSpec，均未開啟既有 Linear skill 正文，但回覆都指向既有 brainstorming 流程。有目錄時從待討論的 E-9603 與 `session` 現況規格開始，無目錄時從純 Linear 需求釐清開始。四次 exit code 0，fixture 比對無變更。這次透過 descriptions 模擬技能發現，詳細輸入、SHA、限制與觀察見 [SuperSpec 逐字短提示實跑](../workflow__elf-superspec/description-check.md#逐字短提示實跑e-517-plan-41)。

## 歷史對照（2.7.0）

對照對象：`workflow/elf-linear-superpowers/SKILL.md` frontmatter 的 description（Task 8 改完後的 2.7.0 版；既有兩句一個字都不動，新句接在句尾）：

```yaml
description: 把 superpowers 生命週期（brainstorming → using-git-worktrees → writing-plans → executing-plans / subagent-driven-development → requesting/receiving-code-review → verification-before-completion → finishing-a-development-branch）接到 Linear ELF EXPRESS 團隊的 [Spec]/[Plan] issue，並涵蓋不改程式的 [維運] 單。當使用者提到 Linear issue 編號（E-xx）、說「照 E-xx 做」、要開新功能、新需求或維運工作，或要執行任何 superpowers 步驟時使用；也用於發版後清理（刪分支、清理 worktree、release-cleanup）與擔任發版審計員。也用於 OpenSpec 與 superpowers 並存時決定哪一份在哪個階段用（`openspec-explore`、`openspec-propose`、`openspec-ff-change`、`openspec-apply-change`、`openspec-verify-change`）、寫或檢查工作單上 Spec 的驗收條件（新增／修改／移除三組與「前提 → 動作 → 結果」情境）、測試全綠後對照 Spec 查完整性／正確性／一致性，以及同一個 Spec 拆成多張 Plan 時的驗證邊界。
```

## 該載入（6 個觸發說法）

| # | 說法 | description 對應的詞 |
|---|------|---------------------|
| 1 | 「OpenSpec 跟 superpowers 都裝了，Spec 階段到底該用哪一個？」 | 「OpenSpec 與 superpowers 並存時決定哪一份在哪個階段用」 |
| 2 | 「幫這張單寫驗收條件，這次有新功能、有改舊行為，還拿掉一個功能」 | 「寫或檢查工作單上 Spec 的驗收條件（新增／修改／移除三組…）」 |
| 3 | 「測試全綠了，幫我對照 Spec 看有沒有漏做，再說能不能開 PR」 | 「測試全綠後對照 Spec 查完整性／正確性／一致性」 |
| 4 | 「用 openspec-verify-change 幫我驗一下這張單」 | 「`openspec-verify-change`」 |
| 5 | 「這個 repo 有 openspec/，我想用 openspec-propose 開 change」 | 「`openspec-propose`」「OpenSpec 與 superpowers 並存」 |
| 6 | 「這張 Spec 拆成兩張 Plan，第一張做完了，幫我跑步驟 6」 | 「同一個 Spec 拆成多張 Plan 時的驗證邊界」＋既有的「要執行任何 superpowers 步驟」 |

## 近似但不該載入（4 個說法）

| # | 說法 | 為什麼不會選到這份 skill |
|---|------|--------------------------|
| 1 | 「把 `_openspec` 更新到最新」 | 新文字沒有「更新／同步上游／install／update」；那是 `lane:upstream`，歸 `skillshare` skill 與 AGENTS.md 的追蹤內容表 |
| 2 | 「skillshare extras 要怎麼設定成同步 rules」 | 沒有 extras／sync／target 之類的詞（歸 `skillshare`；E-57（目錄結構對齊作者模型單）的範圍） |
| 3 | 「分支要從哪裡開、dev 怎麼快轉到 release」 | 新文字沒有分支開法、快轉、`release` 的詞（歸 `elf-team-rule`）。風險：既有文字有「發版後清理（刪分支、清理 worktree、release-cleanup）」，那是清理動作不是分支規則，本單沒有加寬它 |
| 4 | 「幫我跑 dotnet test 看有沒有過」 | 新文字的前提是「測試全綠**後**對照 Spec 查…」，要有 Spec 要對照；只跑測試沒有 Spec、驗收、完整性這類詞（歸 `elf-unit`／`elf-cicd-backend`） |
