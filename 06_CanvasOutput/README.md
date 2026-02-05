# Canvas 輸出系統

本目錄包含 Canvas 輸出功能的產品需求與設計文件。

## 文件

| 文件 | 說明 |
|------|------|
| [PRD-Canvas-Output.md](./PRD-Canvas-Output.md) | Canvas 輸出系統 PRD（方向選擇、Grid 結構、輸出規格） |
| [TDD/](./TDD/) | 技術設計文件（依 .tdd_rules 產生，PhotoStoryCanvasOutput Package） |

## 概述

Canvas 輸出系統讓使用者能：
1. 選擇 Canvas 與照片的橫豎方向
2. 在 Canvas 上編輯（照片 + Widgets）
3. 輸出為指定尺寸的圖片（4×6、5×7、8×10 等）

**設計原則**：以照片為主（方案 B），確保照片比例不變形，輸出時絕不 stretch。

## 相關文件

- [Widget 網格系統](../03_WidgetGrid/PRD-Widget-Grid-System.md)
- [Widget 規格](../05_WidgetSpecs/README.md)
