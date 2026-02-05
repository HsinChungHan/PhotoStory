# 輸出格式選擇與預覽流程

## 1. 流程概述

| 項目 | 值 |
|------|-----|
| 流程名稱 | 輸出格式選擇與預覽 |
| 觸發方式 | 輸出/匯出流程中 |
| 主要目的 | 選擇輸出尺寸，並顯示 letterboxing 或 crop 預覽 |

---

## 2. 序列圖（Clean + TCA：View → Feature → UseCase）

```mermaid
sequenceDiagram
    actor User
    
    box rgb(240,248,255) View Layer
        participant Picker as OutputFormatPicker
        participant Preview as OutputPreviewView
    end
    
    box rgb(245,245,245) Domain Layer
        participant Feature as CanvasOutputFeature
        participant UseCase as ComputeOutputStrategyUseCase
    end
    
    Note over User, UseCase: 選擇輸出格式
    
    User->>Picker: 選擇 4×6 / 5×7 / 8×10...
    Picker->>Feature: .selectOutputFormat(.inch4x6)
    Feature->>Feature: 更新 state.selectedOutputFormat
    Feature->>UseCase: execute(canvasAspect, outputFormat)
    UseCase->>UseCase: 比較 aspect，決定 Letterboxing/Crop
    UseCase-->>Feature: ComputeOutputStrategyOutput(strategy)
    Feature->>Feature: 更新 state.outputStrategy
    Feature-->>Picker: State 更新
    Feature-->>Preview: State 更新
    
    Note over User, UseCase: 預覽顯示
    
    Preview->>Preview: 依 outputStrategy 渲染 letterboxing/crop 效果
```

---

## 3. 輸出策略邏輯（PRD 6.3）

| 情況 | 處理方式 |
|------|----------|
| 輸出 aspect = Canvas aspect | `.directScale`，直接等比縮放 |
| 輸出 aspect ≠ Canvas aspect | `.letterboxing` 或 `.crop`，絕不 stretch |

---

## 4. 預覽顯示規則

| outputStrategy | 預覽效果 |
|----------------|----------|
| `.directScale` | 無額外標示，直接顯示 Canvas |
| `.letterboxing` | 標示留白區域（填白或指定背景色） |
| `.crop` | 標示裁切區域，保留中心 |

---

*章節結束*