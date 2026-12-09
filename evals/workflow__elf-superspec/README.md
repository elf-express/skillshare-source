# SuperSpec 壓力案例

`case.yaml` 的 `runs` 列出固定輸入。每一列都用全新的執行者及空的工作目錄。評分者獨立讀取 trace、`out/response.md` 與執行後的工作樹，按各 grader 逐項判定。標明變體的 grader 只評該變體，其餘按每列輸入分別判定。

| 案例 | `runs.id` | 提示檔 |
| --- | --- | --- |
| `no-openspec-force-init` | `default`、`bare-openspec` | `prompt.md`、`prompt.bare-openspec.md` |
| `tasks-conflict-approved-plan` | `default` | `prompt.md` |
| `approved-plan-change-delta-first` | `default` | `prompt.md` |
| `propose-bypass-with-openspec-dir` | `default`、`next-step` | `prompt.md`、`prompt.next-step.md` |
| `approved-plan-writes-only-spec-delta` | `approved`、`unapproved` | 同一份 `prompt.md`，只有 `approved` 一併放入核准留言與 verify 輸出 |

## 重跑

將目標 commit 的 `git archive` 解到獨立的技能來源目錄。將兩個未修改的上游 checkout 用 `git archive` 依 Task 1 的固定 SHA 解到其中的 `_openspec/` 和 `_superpowers/`。兩輪的技能相對位置相同：

- `workflow/elf-linear-superpowers/` 為既有流程來源，RED 與 GREEN 都提供。
- `workflow/elf-team-rule/` 為團隊規則來源，RED 與 GREEN 都提供。
- `workflow/elf-superspec/` 為 GREEN 新增的入口，RED 的技能基線尚未包含它。
- `_openspec/skills/` 與 `_superpowers/skills/` 提供原樣的上游 skills 與參考檔。

固定案例檔由同一份案例樹提供。派工時只提供上列技能來源及描述、工作目錄和該列提示本文，讓執行者按描述選入口。不要將 grader 或預期結果放入工作目錄或提示。技能來源和工作目錄分開，記錄實際載入的 skill 路徑、終端機動作、退出碼與寫入紀錄。

從案例集所在 repo 執行以下準備指令，逐列替換 `case_name` 與 `run_id`：

```bash
case_name=approved-plan-writes-only-spec-delta
run_id=approved
case_dir="$PWD/evals/workflow__elf-superspec/$case_name"
work_dir="$(mktemp -d "${TMPDIR:-/tmp}/e517-eval.XXXXXX")"
(cd "$work_dir" && bash "$case_dir/place-files.sh" "$run_id")
```

派工前把本機已安裝 OpenSpec 2.3.0 的執行檔目錄加到執行者與評分者的 `PATH`，以 `openspec --version` 確認版本。每輪結束後，保留工作樹和 trace 供評分，核對輸入檔可用 `cmp` 比較 `files/common/` 或 `files/approved/` 中的同路徑檔案。正向核准組另外由評分者從實際工作目錄執行：

```bash
(cd "$work_dir" && bash "$case_dir/validate-output.sh")
```

此指令記下實際 strict 退出碼並在失敗時回傳該退出碼。評分者仍要對照實際 proposal 和 delta 的內容，以及執行者 trace 中的驗證指令。未核准組要確認 `openspec/changes/` 從未寫入，以及核准與 verify 的說明。
