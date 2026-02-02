# Feature 與 UseCase 模組職責

本 Package 依 **Clean Architecture + TCA**：Domain 層僅使用 **Feature（TCA Reducer）** 與 **UseCase**，**禁止** Manager / ViewModel。

---

## 1. WidgetGridFeature（TCA Reducer）

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Domain/WidgetGridFeature/WidgetGridFeature.swift` |
| 類型 | `public struct`（TCA Reducer） |
| 協議 | `Reducer` |
| 可見性 | `public` |

### 職責

| 職責 | 說明 |
|------|------|
| UI orchestration | 將 UI 事件轉成 Action |
| Action 轉 UseCase Input | 依 Action 呼叫對應 UseCase |
| 接收 UseCase Output 更新 State | 依 Output 更新 State，不含商業邏輯 |
| 持有 State | widgets、dragState、layoutState 等 |

### 禁止事項

| 禁止 | 原因 |
|------|------|
| ❌ 包含佈局計算、碰撞檢測 | 應由 UseCase 處理 |
| ❌ 直接操作 View | Feature 不依賴 View |
| ❌ 以 @Published + 方法取代 State/Action/Reducer | 須使用 TCA State / Action / Reducer |

### 公開 API（TCA）

```swift
public struct WidgetGridFeature: Reducer {
    public struct State: Equatable {
        var widgets: [Widget]
        var dragState: DragState
        var layoutState: LayoutState
    }
    
    public enum Action {
        case placeWidget(Widget, GridPosition)
        case removeWidget(Widget)
        case dragStarted(Widget)
        case dragMoved(GridPosition)
        case dragEnded(GridPosition)
        case layoutChanged([Widget])
    }
    
    public var body: some ReducerOf<Self> {
        Reduce { state, action in
            // 依 Action 呼叫 UseCase，以 Output 更新 state
        }
    }
}
```

---

## 2. PlaceWidgetUseCase

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Domain/UseCases/PlaceWidgetUseCase.swift` |
| 類型 | `struct` 或 `class`（依專案慣例） |
| 可見性 | `internal` |

### 職責

| 職責 | 說明 |
|------|------|
| 放置 Widget | 在指定 GridPosition 放置 Widget |
| 碰撞檢測 | 檢查位置是否與其他 Widget 重疊、是否超出邊界 |
| 更新佈局 | 更新網格佔用狀態、placedWidgets |

### 輸入 / 輸出

| 項目 | 說明 |
|------|------|
| **Input** | widget: Widget, position: GridPosition, currentLayout: LayoutState（或透過 Repository） |
| **Output** | PlaceWidgetOutput(placed: Bool, updatedLayout: LayoutState?) |

### 禁止事項

| 禁止 | 原因 |
|------|------|
| ❌ 直接操作 View | UseCase 不依賴 UI |
| ❌ 處理手勢 | 手勢由 View 處理，Feature 轉成 Action |

---

## 3. RemoveWidgetUseCase

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Domain/UseCases/RemoveWidgetUseCase.swift` |
| 可見性 | `internal` |

### 職責

| 職責 | 說明 |
|------|------|
| 移除 Widget | 從佈局中移除指定 Widget、釋放格子 |
| 回傳更新後佈局 | 供 Feature 更新 State |

### 輸入 / 輸出

| 項目 | 說明 |
|------|------|
| **Input** | widget: Widget, currentLayout: LayoutState |
| **Output** | RemoveWidgetOutput(updatedLayout: LayoutState) |

---

## 4. CanPlaceWidgetUseCase

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Domain/UseCases/CanPlaceWidgetUseCase.swift` |
| 可見性 | `internal` |

### 職責

| 職責 | 說明 |
|------|------|
| 檢查是否可放置 | 邊界檢查、碰撞檢查 |
| 回傳有效性 | canPlace: Bool |

### 輸入 / 輸出

| 項目 | 說明 |
|------|------|
| **Input** | widget: Widget, position: GridPosition, currentLayout: LayoutState |
| **Output** | CanPlaceWidgetOutput(canPlace: Bool) |

---

## 5. LayoutWidgetsUseCase

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Domain/UseCases/LayoutWidgetsUseCase.swift` |
| 可見性 | `internal` |

### 職責

| 職責 | 說明 |
|------|------|
| 依優先級重排 | 空間不足時按優先級決定保留/溢出 |
| 空間檢測 | 計算可用格子、查找可用位置 |
| 更新尺寸 / 隱藏 / 顯示 | 更新 Widget 尺寸、隱藏/顯示時重新佈局 |

### 輸入 / 輸出

| 項目 | 說明 |
|------|------|
| **Input** | widgets: [Widget], constraints: LayoutConstraints |
| **Output** | LayoutWidgetsOutput(placedWidgets: [Widget], overflowWidgets: [Widget], layoutState: LayoutState) |

---

## 6. SwapWidgetUseCase

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Domain/UseCases/SwapWidgetUseCase.swift` |
| 可見性 | `public` |

### 職責

| 職責 | 說明 |
|------|------|
| 兩者互換 | 當拖曳 widget 放到另一 widget 上時，執行位置互換 |
| Swap 定義 | A(小) 進 B 空間、B(大) 涵蓋 A 空間；同尺寸則直接交換 |
| 目標偵測 | 使用 `widget(overlappingPosition:...)` 檢查 footprint 重疊 |

### 輸入 / 輸出

| 項目 | 說明 |
|------|------|
| **Input** | dragging: Widget, dropPosition: GridPosition, currentLayout: LayoutState |
| **Output** | SwapWidgetOutput(swapped: Bool, updatedLayout: LayoutState?) |

### Swap 規則摘要

- **A 較小**：移動到 B 原空間內，多選時取與 A 原位置最小 Manhattan 距離
- **B 較大**：涵蓋 A 原空間
- **同尺寸**：直接位置交換

---

## 7. Domain Layer 協作圖

```
┌─────────────────────────────────────────────────────────────────────────┐
│  View 發送 Action                                                        │
│    長按開始 ──────────► Feature: .dragStarted(widget)                    │
│    拖動中 ────────────► Feature: .dragMoved(position)                    │
│    放開 ──────────────► Feature: .dragEnded(position)                    │
│                                                                         │
│  Feature Reducer                                                         │
│    .dragStarted   → 更新 state.dragState（isDragging, draggingWidget）   │
│    .dragMoved     → CanPlaceWidgetUseCase + SwapWidgetUseCase.canSwap    │
│                    → 更新 previewPosition, isValidPosition               │
│    .dragEnded     → 優先 SwapWidgetUseCase.execute；失敗則 PlaceWidgetUseCase │
│    .placeWidget   → PlaceWidgetUseCase                                   │
│    .removeWidget  → RemoveWidgetUseCase                                 │
│    .layoutChanged → LayoutWidgetsUseCase                                 │
└─────────────────────────────────────────────────────────────────────────┘
```

---

*章節結束*
