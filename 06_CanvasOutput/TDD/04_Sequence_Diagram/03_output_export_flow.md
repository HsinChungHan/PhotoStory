# 輸出匯出流程

## 1. 流程概述

| 項目 | 值 |
|------|-----|
| 流程名稱 | 輸出匯出 |
| 觸發方式 | 用戶確認輸出 |
| 主要目的 | 將 Canvas 內容渲染為指定尺寸的圖片並輸出 |

---

## 2. 序列圖（Clean + TCA：View → Feature → UseCase）

```mermaid
sequenceDiagram
    actor User
    
    box rgb(240,248,255) View Layer
        participant View as OutputPreviewView / 輸出按鈕
    end
    
    box rgb(245,245,245) Domain Layer
        participant Feature as CanvasOutputFeature
        participant RenderUseCase as RenderOutputUseCase
    end
    
    Note over User, RenderUseCase: 請求輸出
    
    User->>View: 點擊「輸出」
    View->>Feature: .outputRequested
    Feature->>RenderUseCase: execute(canvasContent, outputFormat, dpi)
    RenderUseCase->>RenderUseCase: 依 outputStrategy 處理 Letterboxing/Crop
    RenderUseCase->>RenderUseCase: 渲染為指定尺寸圖片
    RenderUseCase-->>Feature: RenderOutputOutput(image)
    Feature->>Feature: 發送 Effect（如 onOutputComplete）
    Feature-->>View: 回調主 App 儲存/分享
```

---

## 3. 輸出解析度計算（PRD 6.4）

```
// 以 4×6 inch、300 DPI 為例
outputWidthPx  = 4 * 300 = 1200
outputHeightPx = 6 * 300 = 1800

// 單格像素（與預覽相同的 grid 維度）
cellW_px = outputWidthPx / totalCols
cellH_px = outputHeightPx / totalRows
```

---

## 4. 與主 App 的整合

| 項目 | 說明 |
|------|------|
| 照片來源 | 主 App 提供照片資料 |
| Widget 資料 | 主 App 或 WidgetGrid 提供 Widget 列表與 LayoutState |
| 輸出回調 | Feature 透過 `onOutputComplete: (Data) -> Void` 回調主 App |
| 儲存/分享 | 主 App 負責將輸出圖片儲存或分享 |

---

*章節結束*