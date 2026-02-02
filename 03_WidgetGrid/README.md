# 03. Widget 網格系統 (Widget Grid)

## Feature 說明

七巧板式的 Widget 網格佈局系統，包括：
- 4×2 網格系統（8 格）
- S/M/L/XL 四種 Widget 尺寸
- 拖放定位功能
- 優先級系統
- 內容溢出處理

---

## 核心概念

```
    Col 0   Col 1   Col 2   Col 3
   ┌───────┬───────┬───────┬───────┐
Row 0 │       │       │       │       │
   ├───────┼───────┼───────┼───────┤
Row 1 │       │       │       │       │
   └───────┴───────┴───────┴───────┘

Widget 尺寸：
• S  (1×1) = 1 格
• M  (2×1) = 2 格
• L  (4×1) = 4 格
• XL (4×2) = 8 格（僅心情敘述）
```

---

## 文件列表

| 文件 | 說明 |
|------|------|
| [PRD-Widget-Grid-System.md](./PRD-Widget-Grid-System.md) | Widget 網格系統 PRD |
| [TDD/](./TDD/) | 技術設計文件 |

### TDD 章節

| 章節 | 說明 |
|------|------|
| [00_Overview](./TDD/00_Overview/) | Package 概述 |
| [01_Architecture](./TDD/01_Architecture/) | MVVM + Manager 架構 |
| [02_Module_Responsibility](./TDD/02_Module_Responsibility/) | 模組職責 |
| [03_Domain_Model](./TDD/03_Domain_Model/) | 資料模型 |
| [04_Sequence_Diagram](./TDD/04_Sequence_Diagram/) | 流程序列圖 |
| [05_Test_Scenarios](./TDD/05_Test_Scenarios/) | 測試案例 |

---

## 實作技術

| 項目 | 選擇 |
|------|------|
| 框架 | SwiftUI |
| 封裝 | Swift Package |
| 架構 | MVVM + Manager |

---

## 相關 Feature

| Feature | 關係 |
|---------|------|
| [02_CanvasLayout](../02_CanvasLayout/) | 整合到畫布的 Widget 區域 |
| [04_WidgetEditor](../04_WidgetEditor/) | 編輯 UI 操作此網格系統 |
