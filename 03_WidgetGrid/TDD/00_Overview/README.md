# 00. Overview - Package 概述

## 目錄

- [01_package_overview.md](./01_package_overview.md) - Package 完整概述

---

## Package 簡介

**PhotoStoryWidgetGrid** 是一個 SwiftUI Package，提供「七巧板式」的 Widget 網格佈局系統。

### 核心功能

| 功能 | 說明 |
|------|------|
| 網格系統 | 4×2 = 8 格的固定網格 |
| Widget 尺寸 | S (1×1)、M (2×1)、L (4×1)、XL (4×2) |
| 拖放定位 | 長按拖動 Widget 到指定位置 |
| 優先級系統 | 空間不足時決定保留哪些 Widget |
| 內容溢出處理 | 自動換行 → 截斷 + ... |

### 設計原則

```
1. Canvas 純預覽，所有操作在控制欄
2. Widget 佔固定格子，內容自動換行/截斷
3. 優先級僅在空間衝突時生效
4. 隱藏的 Widget 不佔空間
```

---

## 來源文件

本 TDD 基於以下 PRD 生成：

- **主要 PRD**: [`PRD-Widget-Grid-System.md`](../../PRD-Widget-Grid-System.md)
- **相關 PRD**: [`PRD-Widget-Editor.md`](../../../04_WidgetEditor/PRD-Widget-Editor.md)
