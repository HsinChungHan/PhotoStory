# CanvasOutput - Tech Design Document

## 文件概述

| 項目 | 說明 |
|------|------|
| 專案名稱 | PhotoStoryCanvasOutput |
| 專案類型 | Swift Package（純 UI） |
| 目標平台 | iOS 15+, macOS 12+ |
| 框架 | SwiftUI |
| 版本 | v1.0 |
| 最後更新 | 2026-02-06 |
| TDD Rules | 依 `PhotoStoryDocs/.tdd_rules` 規範 | TDD 生成規範 |

---

## 相關文件

| 文件 | 路徑 | 說明 |
|------|------|------|
| PRD | [`PRD-Canvas-Output.md`](../PRD-Canvas-Output.md) | 產品需求文件 |
| Widget 網格系統 | [`03_WidgetGrid/PRD-Widget-Grid-System.md`](../../03_WidgetGrid/PRD-Widget-Grid-System.md) | Grid 渲染、LayoutState |
| Widget 規格 | [`05_WidgetSpecs/README.md`](../../05_WidgetSpecs/README.md) | Widget 規格 |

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
Phase 1: Domain Model + Canvas 設定
    ↓
Phase 2: Grid 維度整合
    ↓
Phase 3: 輸出 pipeline（Letterboxing / Crop）
    ↓
Phase 4: 輸出前預覽與驗證
```

---

*文件版本：v1.0*  
*最後更新：2026-02-06*
