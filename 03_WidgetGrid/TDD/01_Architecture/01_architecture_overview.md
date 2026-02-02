# 架構概覽與模組關係

本架構依 **Clean Architecture + TCA**：僅使用 View、Feature、UseCase、Domain Model（可選 Repository）。**禁止** Manager / ViewModel 作為 Domain 層。

## 1. 整體架構圖

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           PhotoStoryWidgetGrid                               │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌─────────────────────────────── View Layer ───────────────────────────┐  │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐      │  │
│  │  │ WidgetGridView  │  │   WidgetCell    │  │   GridOverlay   │      │  │
│  │  │   (主入口)       │  │  (單個 Widget)  │  │  (網格線覆蓋)   │      │  │
│  │  └────────┬────────┘  └────────┬────────┘  └────────┬────────┘      │  │
│  │           └────────────────────┼────────────────────┘                │  │
│  └────────────────────────────────┼─────────────────────────────────────┘  │
│                                   │ View 觸發 Feature Action               │
│                                   ▼                                        │
│  ┌───────────────────────── Domain Layer ───────────────────────────────┐  │
│  │  Feature (TCA Reducer)     │     UseCase Layer                        │  │
│  │  ┌─────────────────────┐   │   ┌─────────────────────────────────┐  │  │
│  │  │ WidgetGridFeature   │   │   │ PlaceWidgetUseCase               │  │  │
│  │  │ • State 管理         │───┼──▶│ RemoveWidgetUseCase             │  │  │
│  │  │ • Action → UseCase  │   │   │ CanPlaceWidgetUseCase           │  │  │
│  │  │ • Output → State     │   │   │ LayoutWidgetsUseCase            │  │  │
│  │  └─────────────────────┘   │   └─────────────────────────────────┘  │  │
│  └────────────────────────────┼─────────────────────────────────────────┘  │
│                               │                                            │
│                               ▼                                            │
│  ┌─────────────────────── Domain Model Layer ───────────────────────────┐  │
│  │  Widget │ WidgetSize │ WidgetType │ GridPosition │ LayoutState │ ...   │  │
│  └───────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 2. 模組依賴關係

### 2.1 依賴矩陣

| 模組 | 依賴於 | 被依賴於 |
|------|--------|----------|
| `WidgetGridView` | WidgetGridFeature (Store), WidgetCell, GridOverlay | 主 App |
| `WidgetCell` | Widget, WidgetSize | WidgetGridView |
| `GridOverlay` | GridPosition, LayoutState | WidgetGridView |
| `WidgetGridFeature` | PlaceWidgetUseCase, RemoveWidgetUseCase, CanPlaceWidgetUseCase, LayoutWidgetsUseCase 等 | WidgetGridView |
| 各 **UseCase** | Widget, GridPosition, LayoutState 等 Domain Model | WidgetGridFeature |
| `Widget` | WidgetSize, WidgetType, GridPosition, WidgetConfig | 所有上層模組 |

依賴方向：**View → Feature → UseCase → Domain Model**（禁止越層）。

### 2.2 依賴圖

```mermaid
flowchart TD
    subgraph ViewLayer["View Layer"]
        WGV[WidgetGridView]
        WC[WidgetCell]
        GO[GridOverlay]
    end
    
    subgraph DomainLayer["Domain Layer"]
        subgraph FeatureLayer["Feature Layer"]
            WGF[WidgetGridFeature]
        end
        subgraph UseCaseLayer["UseCase Layer"]
            PWU[PlaceWidgetUseCase]
            RWU[RemoveWidgetUseCase]
            CPU[CanPlaceWidgetUseCase]
            LWU[LayoutWidgetsUseCase]
        end
    end
    
    subgraph DomainModel["Domain Model Layer"]
        W[Widget]
        WS[WidgetSize]
        GP[GridPosition]
        LS[LayoutState]
    end
    
    WGV --> WGF
    WGV --> WC
    WGV --> GO
    WC --> W
    WC --> WS
    GO --> GP
    GO --> LS
    WGF --> PWU
    WGF --> RWU
    WGF --> CPU
    WGF --> LWU
    PWU --> W
    PWU --> GP
    PWU --> LS
    RWU --> W
    LWU --> W
    LWU --> LS
```

---

## 3. 各層職責

### 3.1 View Layer

| 模組 | 職責 | 禁止事項 |
|------|------|----------|
| `WidgetGridView` | 整合子視圖、處理手勢、觸發 Feature Action | 不可包含佈局邏輯、不可直接呼叫 UseCase |
| `WidgetCell` | 渲染單個 Widget 的內容和樣式 | 不可直接修改 Feature State |
| `GridOverlay` | 渲染網格線和放置預覽 | 不可包含碰撞檢測邏輯 |

### 3.2 Domain Layer（Feature + UseCase）

| 模組 | 層級 | 職責 | 禁止事項 |
|------|------|------|----------|
| `WidgetGridFeature` | Feature (TCA Reducer) | 持有 State、接收 Action、呼叫 UseCase、依 Output 更新 State | 不可包含商業邏輯、不可直接操作 View |
| `PlaceWidgetUseCase` | UseCase | 放置 Widget、碰撞檢測、更新佈局 | 不可直接操作 View |
| `RemoveWidgetUseCase` | UseCase | 移除 Widget、釋放格子 | 同上 |
| `CanPlaceWidgetUseCase` | UseCase | 檢查指定位置是否可放置 | 同上 |
| `LayoutWidgetsUseCase` | UseCase | 依優先級重排、空間不足時溢出 | 同上 |

### 3.3 Domain Model Layer

| 模組 | 職責 | 禁止事項 |
|------|------|----------|
| `Widget` | Widget 的完整資料結構 | 不可包含 View 邏輯 |
| `WidgetSize` | 定義 S/M/L/XL 尺寸及格子佔用 | 不可依賴其他 Model |
| `WidgetType` | 定義 Widget 類型枚舉 | 不可依賴其他 Model |
| `GridPosition` | 定義網格位置 (col, row) | 不可依賴其他 Model |
| `LayoutState` | 佈局狀態快照 | 不可依賴 Manager |
| `WidgetConfig` | Widget 特定配置 | 不可依賴 View |

---

## 4. 資料流

### 4.1 單向資料流（TCA）

```
┌─────────────────────────────────────────────────────────────────────────┐
│  User Action (拖動)                                                      │
│       │                                                                  │
│       ▼                                                                  │
│  WidgetGridView 發送 Feature Action（如 .dragMoved(position)）           │
│       │                                                                  │
│       ▼                                                                  │
│  WidgetGridFeature Reducer 收到 Action，呼叫 CanPlaceWidgetUseCase       │
│       │                                                                  │
│       ▼                                                                  │
│  UseCase 回傳 Output（canPlace: Bool, previewPosition）                  │
│       │                                                                  │
│       ▼                                                                  │
│  Feature 更新 State（dragState.previewPosition, isValidPosition）        │
│       │                                                                  │
│       ▼                                                                  │
│  View 依 Store 訂閱重繪                                                 │
└─────────────────────────────────────────────────────────────────────────┘
```

### 4.2 狀態管理（TCA State / Action / Reducer）

**禁止**以 Manager 的 `@Published` + 方法取代；須使用 **State、Action、Reducer**。

| 概念 | 說明 |
|------|------|
| **State** | 單一不可變結構：`widgets`、`dragState`（isDragging、draggingWidget、previewPosition、isValidPosition）、`layoutState`（grid、placedWidgets、overflowWidgets、usedCells） |
| **Action** | 枚舉：`.placeWidget(Widget, GridPosition)`、`.removeWidget(Widget)`、`.dragStarted(Widget)`、`.dragMoved(GridPosition)`、`.dragEnded(GridPosition)`、`.layoutChanged` 等 |
| **Reducer** | `(State, Action) -> (State, Effect)`：根據 Action 呼叫對應 UseCase，以 Output 更新 State；非同步或副作用以 Effect 處理 |
| **Store** | 持有 State、發送 Action、驅動 View 訂閱 |

---

## 5. Package 目錄結構

```
PhotoStoryWidgetGrid/
├── Package.swift
├── Sources/
│   └── PhotoStoryWidgetGrid/
│       ├── Domain/
│       │   ├── Widget.swift, WidgetType.swift, WidgetSize.swift
│       │   ├── GridPosition.swift, LayoutState.swift, WidgetConfig.swift
│       │   ├── WidgetGridFeature/
│       │   │   ├── WidgetGridFeature.swift      # TCA Reducer
│       │   │   └── WidgetGridState.swift
│       │   └── UseCases/
│       │       ├── PlaceWidgetUseCase.swift
│       │       ├── RemoveWidgetUseCase.swift
│       │       ├── CanPlaceWidgetUseCase.swift
│       │       └── LayoutWidgetsUseCase.swift
│       │
│       ├── Views/
│       │   ├── WidgetGridView.swift
│       │   ├── WidgetCell.swift
│       │   ├── GridOverlay.swift
│       │   └── DragPreview.swift
│       │
│       ├── Utils/
│       │   ├── TextTruncation.swift
│       │   └── GridCalculations.swift
│       │
│       └── Extensions/
│           └── View+Gestures.swift
│
└── Tests/
    └── PhotoStoryWidgetGridTests/
        ├── WidgetGridFeatureTests.swift
        ├── PlaceWidgetUseCaseTests.swift
        ├── CanPlaceWidgetUseCaseTests.swift
        ├── WidgetTests.swift
        └── CollisionDetectionTests.swift
```

---

## 6. 公開 API vs 內部實現

### 6.1 公開 API (public)

```swift
// Domain Model
public struct Widget
public enum WidgetSize
public enum WidgetType
public struct GridPosition

// Domain Layer - Feature (TCA)
public struct WidgetGridFeature: Reducer  // State, Action, body: Reduce

// Views
public struct WidgetGridView

// Protocols (供主 App 實現)
public protocol WidgetGridDelegate
```

### 6.2 內部實現 (internal)

```swift
// Views
internal struct WidgetCell
internal struct GridOverlay
internal struct DragPreview

// UseCases
internal struct PlaceWidgetUseCase
internal struct RemoveWidgetUseCase
internal struct CanPlaceWidgetUseCase
internal struct LayoutWidgetsUseCase

// Utils
internal struct TextTruncation
internal struct GridCalculations
```

---

*章節結束*
