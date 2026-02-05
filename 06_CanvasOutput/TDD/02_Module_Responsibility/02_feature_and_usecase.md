# Feature 與 UseCase 模組職責

本 Package 依 **Clean Architecture + TCA**：Domain 層僅使用 **Feature（TCA Reducer）** 與 **UseCase**，**禁止** Manager / ViewModel。

---

## 1. CanvasOutputFeature（TCA Reducer）

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Domain/CanvasOutputFeature/CanvasOutputFeature.swift` |
| 類型 | `public struct`（TCA Reducer） |
| 協議 | `Reducer` |
| 可見性 | `public` |

### 職責

| 職責 | 說明 |
|------|------|
| UI orchestration | 將 UI 事件轉成 Action |
| Action 轉 UseCase Input | 依 Action 呼叫對應 UseCase |
| 接收 UseCase Output 更新 State | 依 Output 更新 State |
| 持有 State | canvasConfig、selectedOutputFormat、gridDimensions、outputStrategy |

### 禁止事項

| 禁止 | 原因 |
|------|------|
| ❌ 包含 Grid 維度查表邏輯 | 應由 UseCase 處理 |
| ❌ 直接操作 View | Feature 不依賴 View |
| ❌ 以 @Published + 方法取代 State/Action/Reducer | 須使用 TCA State / Action / Reducer |

### 公開 API（TCA）

```swift
public struct CanvasOutputFeature: Reducer {
    public struct State: Equatable {
        var canvasConfig: CanvasConfig
        var selectedOutputFormat: OutputFormat?
        var gridDimensions: CanvasGridDimensions?
        var outputStrategy: OutputStrategy?
    }
    
    public enum Action {
        case selectCanvasOrientation(CanvasOrientation)
        case selectPhotoOrientation(PhotoOrientation)
        case selectOutputFormat(OutputFormat)
        case outputRequested
    }
    
    public var body: some ReducerOf<Self> {
        Reduce { state, action in
            // 依 Action 呼叫 UseCase，以 Output 更新 state
        }
    }
}
```

---

## 2. GetGridDimensionsUseCase

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Domain/UseCases/GetGridDimensionsUseCase.swift` |
| 可見性 | `internal` |

### 職責

| 職責 | 說明 |
|------|------|
| Grid 維度查表 | 依 (canvasOrientation, photoOrientation) 回傳 CanvasGridDimensions |
| 對照 PRD 5.2 | totalCols、totalRows、photoCols、photoRows |

### 輸入 / 輸出

| 項目 | 說明 |
|------|------|
| **Input** | canvasOrientation: CanvasOrientation, photoOrientation: PhotoOrientation |
| **Output** | GetGridDimensionsOutput(dimensions: CanvasGridDimensions) |

### 對照表（PRD 5.2）

| Canvas 方向 | 照片方向 | totalCols | totalRows | photoCols | photoRows |
|-------------|----------|-----------|-----------|-----------|-----------|
| 豎向 (2:3) | 橫向 (3:2) | 6 | 6 | 6 | 4 |
| 豎向 (2:3) | 豎向 (2:3) | 6 | 8 | 6 | 6 |
| 橫向 (3:2) | 橫向 (3:2) | 6 | 4 | 6 | 4 |
| 橫向 (3:2) | 豎向 (2:3) | 6 | 6 | 4 | 6 |

---

## 3. ComputeOutputStrategyUseCase

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Domain/UseCases/ComputeOutputStrategyUseCase.swift` |
| 可見性 | `internal` |

### 職責

| 職責 | 說明 |
|------|------|
| 輸出策略計算 | 依 outputFormat.aspect 與 canvasAspect 決定 Letterboxing 或 Crop |
| 絕不 stretch | 僅支援等比縮放、Letterboxing、Crop |

### 輸入 / 輸出

| 項目 | 說明 |
|------|------|
| **Input** | canvasAspect: CGFloat, outputFormat: OutputFormat |
| **Output** | ComputeOutputStrategyOutput(strategy: OutputStrategy) |

### 策略規則（PRD 6.3）

| 情況 | 處理方式 |
|------|----------|
| 輸出 aspect = Canvas aspect | 直接等比縮放 |
| 輸出 aspect ≠ Canvas aspect | Letterboxing 或 Crop |

---

## 4. RenderOutputUseCase（可選）

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Domain/UseCases/RenderOutputUseCase.swift` |
| 可見性 | `internal` |

### 職責

| 職責 | 說明 |
|------|------|
| 渲染輸出 | 將 Canvas 內容（照片 + Widgets）渲染為指定尺寸的圖片 |
| DPI 計算 | 依 outputFormat 與 DPI（如 300）計算像素尺寸 |

### 輸入 / 輸出

| 項目 | 說明 |
|------|------|
| **Input** | canvasContent: CanvasContent, outputFormat: OutputFormat, dpi: Int |
| **Output** | RenderOutputOutput(image: CGImage 或 Data) |

**備註**：可依實作決定由主 App 或本 Package 負責實際繪製。

---

## 5. Domain Layer 協作圖

```
┌─────────────────────────────────────────────────────────────────────────┐
│  View 發送 Action                                                        │
│    選擇 Canvas 方向 ────► Feature: .selectCanvasOrientation               │
│    選擇照片方向 ────────► Feature: .selectPhotoOrientation               │
│    選擇輸出格式 ────────► Feature: .selectOutputFormat                    │
│    請求輸出 ────────────► Feature: .outputRequested                        │
│                                                                         │
│  Feature Reducer                                                         │
│    .selectCanvasOrientation → 更新 canvasConfig，呼叫 GetGridDimensions │
│    .selectPhotoOrientation  → 更新 canvasConfig，呼叫 GetGridDimensions  │
│    .selectOutputFormat       → 更新 selectedOutputFormat，呼叫 ComputeOutputStrategy │
│    .outputRequested          → 呼叫 RenderOutputUseCase（可選）           │
└─────────────────────────────────────────────────────────────────────────┘
```

---

*章節結束*