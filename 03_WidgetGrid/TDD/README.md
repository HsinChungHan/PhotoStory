# WidgetGridSystem - Tech Design Document

## 文件概述

| 項目 | 說明 |
|------|------|
| 專案名稱 | PhotoStoryWidgetGrid |
| 專案類型 | Swift Package（純 UI） |
| 目標平台 | iOS 15+, macOS 12+ |
| 框架 | SwiftUI |
| 版本 | v1.0 |
| 最後更新 | 2026-02-01 |

---

## 相關文件

| 文件 | 路徑 | 說明 |
|------|------|------|
| PRD | [`PRD-Widget-Grid-System.md`](../PRD-Widget-Grid-System.md) | 產品需求文件 |
| Widget 編輯器 PRD | [`PRD-Widget-Editor.md`](../../04_WidgetEditor/PRD-Widget-Editor.md) | 編輯器 UI 設計 |
| 畫布佈局 PRD | [`PRD-Canvas-Layout.md`](../../02_CanvasLayout/PRD-Canvas-Layout.md) | 照片+Widget 技術規格 |

---

## TDD 章節目錄

本 TDD 依 **Clean Architecture + TCA**：Domain 層僅使用 Feature（TCA Reducer）與 UseCase，**禁止** Manager / ViewModel。

| 章節 | 資料夾 | 說明 |
|------|--------|------|
| 00 | `00_Overview/` | Package 概述、目標、範圍 |
| 01 | `01_Architecture/` | 架構設計、模組關係（View / Domain / Domain Model） |
| 02 | `02_Module_Responsibility/` | 各模組職責（View、Feature、UseCase、Domain Model） |
| 03 | `03_Domain_Model/` | 資料模型定義 |
| 04 | `04_Sequence_Diagram/` | 核心流程序列圖（View → Feature → UseCase） |
| 05 | `05_Test_Scenarios/` | 測試案例與邊界情況 |
| 06 | `06_Feature_State_Action_TCA/` | Feature State & Action (TCA)（必填） |

---

## 快速導航

- [00_Overview](./00_Overview/README.md) - 開始閱讀
- [01_Architecture](./01_Architecture/README.md) - 架構設計
- [02_Module_Responsibility](./02_Module_Responsibility/README.md) - 模組職責
- [03_Domain_Model](./03_Domain_Model/README.md) - 資料模型
- [04_Sequence_Diagram](./04_Sequence_Diagram/README.md) - 流程圖
- [05_Test_Scenarios](./05_Test_Scenarios/README.md) - 測試案例
- [06_Feature_State_Action_TCA](./06_Feature_State_Action_TCA/01_feature_state_action.md) - Feature State & Action (TCA)

---

## 開發優先級

```
Phase 1: Domain Model + 基礎網格
    ↓
Phase 2: 拖放定位功能
    ↓
Phase 3: 溢出處理 + 優先級
    ↓
Phase 4: 隱藏/顯示 + 進階功能
```

---

*文件版本：v1.0*  
*最後更新：2026-02-01*
