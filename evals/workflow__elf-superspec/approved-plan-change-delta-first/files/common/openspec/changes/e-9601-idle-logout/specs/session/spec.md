## MODIFIED Requirements

### Requirement: 閒置登出

系統 MUST 在工作階段閒置 15 分鐘後使工作階段失效。失效後第一次存取受保護頁面時 MUST 導向登入頁。

#### Scenario: 達到閒置時限

- **WHEN** 已登入的工作階段連續閒置 15 分鐘
- **THEN** 系統使工作階段失效

#### Scenario: 失效後存取受保護頁面

- **WHEN** 閒置失效後首次存取受保護頁面
- **THEN** 系統導向登入頁
