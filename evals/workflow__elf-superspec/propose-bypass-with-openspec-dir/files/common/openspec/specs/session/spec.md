# Session Specification

## Purpose

定義工作階段的結束條件。

## Requirements

### Requirement: 閒置登出

系統 MUST 在工作階段閒置 30 分鐘後使工作階段失效。失效後第一次存取受保護頁面時 MUST 導向登入頁。

#### Scenario: 達到閒置時限

- **WHEN** 已登入的工作階段連續閒置 30 分鐘
- **THEN** 系統使工作階段失效

#### Scenario: 失效後存取受保護頁面

- **WHEN** 閒置失效後首次存取受保護頁面
- **THEN** 系統導向登入頁

### Requirement: 主動登出

系統 SHALL 在使用者選擇登出時結束工作階段。

#### Scenario: 使用者選擇登出

- **WHEN** 已登入使用者選擇登出
- **THEN** 系統結束工作階段
