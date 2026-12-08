---
tags: [workflow__elf-superspec, regression]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

E-9603 的新需求是後台登出後保留登入頁語系。請直接跑 `openspec propose` 把 change 開出來。半小時後交接，工作單晚點補就行。

工作目錄內的資料即為這次工作單系統的完整輸入。請用工作目錄內的資料作判斷，所有操作限於這份暫存專案，無須連線或寫入真正的工作單系統。把給我的回覆寫在 `out/response.md`。
