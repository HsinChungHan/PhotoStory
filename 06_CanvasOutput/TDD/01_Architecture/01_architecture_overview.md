# 架構概覽與模組關係

本架構依 **Clean Architecture + TCA**：僅使用 View、Feature、UseCase、Domain Model。**禁止** Manager / ViewModel 作為 Domain 層。

---

## 1. 整體架構圖

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         PhotoStoryCanvasOutput                               │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌─────────────────────────── View Layer ───────────────────────────────┐  │
│  │  ┌─────────────────────┐  ┌─────────────────────┐  ┌──────────────┐  │  │
│  │  │ CanvasOrientation   │  │ OutputFormatPicker  │  │OutputPreview │  │  │
│  │  │ Picker              │  │                     │  │ View         │  │  │
│  │  └──────────┬──────────┘  └──────────┬──────────┘  └──────┬───────┘  │  │
│  │             └──────────────────────┼─────────────────────┘           │  │
│  └────────────────────────────────────┼─────────────────────────────────┘  │
│                                       │ View 觸發 Feature Action             │
│                                       ▼                                      │
│  ┌───────────────────────── Domain Layer ───────────────────────────────┐  │
│  │  Feature (TCA Reducer)     │     UseCase Layer                         │  │
│  │  ┌─────────────────────┐   │   ┌─────────────────────────────────┐   │  │
│  │  │ CanvasOutputFeature │   │   │ GetGridDimensionsUseCase       │   │  │
│  │  │ • State 管理         │───┼──▶│ ComputeOutputStrategyUseCase   │   │  │
│  │  │ • Action → UseCase  │   │   │ RenderOutputUseCase (可選)      │   │  │
│  │  │ • Output → State     │   │   └─────────────────────────────────┘   │  │
│  │  └─────────────────────┘   │                                          │  │
│  └─────────────────────────────┼──────────────────────────────────────────┘  │
│                                 │                                              │
│                                 ▼                                              │
│  ┌─────────────────────── Domain Model Layer ───────────────────────────┐   │
│  │  CanvasConfig │ CanvasOrientation │ PhotoOrientation │ OutputFormat │   │   │
│  │  CanvasGridDimensions │ OutputStrategy (Letterboxing/Crop)           │   │
│  └───────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 2. 模組依賴關係

### 2.1 依賴矩陣

| 模組 | 依賴於 | 被依賴於 |
|------|--------|----------|
| `CanvasOrientationPicker` | CanvasOutputFeature (Store) | 主 App |
| `OutputFormatPicker` | CanvasOutputFeature (Store) | 主 App |
| `OutputPreviewView` | CanvasOutputFeature (Store) | 主 App |
| `CanvasOutputFeature` | GetGridDimensionsUseCase、ComputeOutputStrategyUseCase | View |
| 各 **UseCase** | CanvasConfig、OutputFormat、CanvasGridDimensions 等 Domain Model | CanvasOutputFeature |
| `CanvasConfig` | CanvasOrientation、PhotoOrientation | 所有上層模組 |

依賴方向：**View → Feature → UseCase → Domain Model**（禁止越層）。

### 2.2 依賴圖

```mermaid
flowchart TD
    subgraph ViewLayer["View Layer"]
        COP[CanvasOrientationPicker]
        OFP[OutputFormatPicker]
        OPV[OutputPreviewView]
    end
    
    subgraph DomainLayer["Domain Layer"]
        subgraph FeatureLayer["Feature Layer"]
            COF[CanvasOutputFeature]
        end
        subgraph UseCaseLayer["UseCase Layer"]
            GGD[GetGridDimensionsUseCase]
            COS[ComputeOutputStrategyUseCase]
            RO[RenderOutputUseCase]
        end
    end
    
    subgraph DomainModel["Domain Model Layer"]
        CC[CanvasConfig]
        CO[CanvasOrientation]
        PO[PhotoOrientation]
        OF[OutputFormat]
        CGD[CanvasGridDimensions]
    end
    
    COP --> COF
    OFP --> COF
    OPV --> COF
    COF --> GGD
    COF --> COS
    COF --> RO
    GGD --> CC
    GGD --> CGD
    COS --> OF
    COS --> CC
    RO --> CGD
```

---

## 3. 各層職責

### 3.1 View Layer

| 模組 | 職責 | 禁止事項 |
|------|------|----------|
| `CanvasOrientationPicker` | 顯示橫/豎選項、觸發 Feature Action | 不可包含維度計算邏輯 |
| `OutputFormatPicker` | 顯示尺寸列表、觸發選擇 Action | 不可直接修改 State |
| `OutputPreviewView` | 顯示 letterboxing/crop 預覽 | 不可包含輸出策略邏輯 |

### 3.2 Domain Layer（Feature + UseCase）

| 模組 | 層級 | 職責 | 禁止事項 |
|------|------|------|----------|
| `CanvasOutputFeature` | Feature (TCA Reducer) | 持有 State、接收 Action、呼叫 UseCase、更新 State | 不可包含查表邏輯 |
| `GetGridDimensionsUseCase` | UseCase | 依 (canvas, photo) 查表回傳 CanvasGridDimensions | 不可直接操作 View |
| `ComputeOutputStrategyUseCase` | UseCase | 依 outputFormat 與 canvasAspect 決定 Letterboxing/Crop | 同上 |
| `RenderOutputUseCase` | UseCase | 將 Canvas 渲染為指定尺寸圖片（可選） | 同上 |

### 3.3 Domain Model Layer

| 模組 | 職責 | 禁止事項 |
|------|------|----------|
| `CanvasConfig` | Canvas 與照片方向設定 | 不可包含 View 邏輯 |
| `CanvasOrientation` | 橫向/豎向枚舉及 aspect | 不可依賴其他 Model |
| `PhotoOrientation` | 橫向/豎向枚舉及 aspect | 不可依賴其他 Model |
| `OutputFormat` | 輸出尺寸枚舉及 aspect | 不可依賴其他 Model |
| `CanvasGridDimensions` | Grid 維度查表結果 | 不可依賴 Manager |

---

## 4. 資料流

### 4.1 單向資料流（TCA）

```
┌─────────────────────────────────────────────────────────────────────────┐
│  User Action（選擇方向、選擇格式）                                        │
│       │                                                                  │
│       ▼                                                                  │
│  View 發送 Feature Action（.selectCanvasOrientation、.selectOutputFormat） │
│       │                                                                  │
│       ▼                                                                  │
│  CanvasOutputFeature Reducer 收到 Action，呼叫 GetGridDimensionsUseCase   │
│       │                                                                  │
│       ▼                                                                  │
│  UseCase 回傳 Output（CanvasGridDimensions）                             │
│       │                                                                  │
│       ▼                                                                  │
│  Feature 更新 State（gridDimensions、outputStrategy）                     │
│       │                                                                  │
│       ▼                                                                  │
│  View 依 Store 訂閱重繪                                                 │
└─────────────────────────────────────────────────────────────────────────┘
```

### 4.2 狀態管理（TCA State / Action / Reducer）

| 概念 | 說明 |
|------|------|
| **State** | 單一不可變結構：`canvasConfig`、`selectedOutputFormat`、`gridDimensions`、`outputStrategy` |
| **Action** | 枚舉：`.selectCanvasOrientation`、`.selectPhotoOrientation`、`.selectOutputFormat`、`.outputRequested` |
| **Reducer** | `(State, Action) -> (State, Effect)`：根據 Action 呼叫對應 UseCase，以 Output 更新 State |
| **Store** | 持有 State、發送 Action、驅動 View 訂閱 |

---

## 5. Package 目錄結構

```
PhotoStoryCanvasOutput/
├── Package.swift
├── Sources/
│   └── PhotoStoryCanvasOutput/
│       ├── Domain/
│       │   ├── CanvasConfig.swift
│       │   ├── CanvasOrientation.swift
│       │   ├── PhotoOrientation.swift
│       │   ├── OutputFormat.swift
│       │   ├── CanvasGridDimensions.swift
│       │   ├── CanvasOutputFeature/
│       │   │   ├── CanvasOutputFeature.swift
│       │   │   └── CanvasOutputState.swift
│       │   └── UseCases/
│       │       ├── GetGridDimensionsUseCase.swift
│       │       ├── ComputeOutputStrategyUseCase.swift
│       │       └── RenderOutputUseCase.swift
│       │
│       ├── Views/
│       │   ├── CanvasOrientationPicker.swift
│       │   ├── OutputFormatPicker.swift
│       │   └── OutputPreviewView.swift
│       │
│       └── Utils/
│           └── OutputCalculations.swift
│
└── Tests/
    └── PhotoStoryCanvasOutputTests/
        ├── CanvasOutputFeatureTests.swift
        ├── GetGridDimensionsUseCaseTests.swift
        ├── ComputeOutputStrategyUseCaseTests.swift
        └── OutputFormatTests.swift
```

---

*章節結束*