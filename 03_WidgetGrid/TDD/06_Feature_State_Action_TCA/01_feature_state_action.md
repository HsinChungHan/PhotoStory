# Feature State & Action (TCA)

本章節依 **TDD rules** 要求：每個 Feature 須定義 **State、Action、Reducer**，且**禁止**以 Manager 的 `@Published` + 方法取代。

---

## 1. WidgetGridFeature State

### 1.1 State 結構

| 欄位 | 類型 | 說明 |
|------|------|------|
| `widgets` | `[Widget]` | 當前所有 Widget（含已放置與溢出） |
| `dragState` | `DragState` | 拖動中狀態：是否拖動、拖動中的 Widget、預覽位置、是否有效 |
| `layoutState` | `LayoutState` | 佈局快照：grid 佔用、placedWidgets、overflowWidgets、usedCells |

### 1.2 DragState（巢狀）

| 欄位 | 類型 | 說明 |
|------|------|------|
| `isDragging` | `Bool` | 是否正在拖動 |
| `draggingWidget` | `Widget?` | 正在拖動的 Widget |
| `dragLocation` | `CGPoint` | 拖動位置（供 View 渲染預覽） |
| `previewPosition` | `GridPosition?` | 吸附後的網格預覽位置 |
| `isValidPosition` | `Bool` | 預覽位置是否可放置 |
| `showGrid` | `Bool` | 是否顯示網格線 |

### 1.3 約束

- State 為**不可變**；更新時建立新實例（TCA 模式）。
- State **不保存 DTO**，不依賴 Client / Repository / API（本 Feature 為純 UI，可選 in-memory Repository）。

---

## 2. WidgetGridFeature Action

### 2.1 Action 枚舉

| Action | 參數 | 說明 | 觸發 UseCase |
|--------|------|------|--------------|
| `placeWidget(Widget, GridPosition)` | widget, position | 放置 Widget 到指定位置 | PlaceWidgetUseCase |
| `removeWidget(Widget)` | widget | 移除 Widget | RemoveWidgetUseCase |
| `dragStarted(Widget)` | widget | 長按開始拖動 | （更新 dragState；可選 StartDragUseCase） |
| `dragMoved(GridPosition)` | position | 拖動中更新預覽位置 | CanPlaceWidgetUseCase |
| `dragEnded(GridPosition)` | position | 放開手指，結束拖動 | 優先 SwapWidgetUseCase；失敗則 PlaceWidgetUseCase |
| `layoutChanged([Widget])` | widgets | 外部傳入新列表後重排 | LayoutWidgetsUseCase |
| `updateSize(widgetId: String, WidgetSize)` | id, size | 更新 Widget 尺寸 | LayoutWidgetsUseCase |
| `hideWidget(Widget)` | widget | 隱藏 Widget | LayoutWidgetsUseCase |
| `showWidget(Widget)` | widget | 顯示 Widget | LayoutWidgetsUseCase |

### 2.2 內部 Action（UseCase 回傳）

| Action | 說明 |
|--------|------|
| `placeWidgetResponse(Result<PlaceWidgetOutput, Error>)` | PlaceWidgetUseCase 回傳 |
| `canPlaceResponse(CanPlaceWidgetOutput)` | CanPlaceWidgetUseCase 回傳（拖動中即時） |
| `layoutWidgetsResponse(LayoutWidgetsOutput)` | LayoutWidgetsUseCase 回傳 |

---

## 3. Action → UseCase 對照

| Action | 呼叫 UseCase | 說明 |
|--------|--------------|------|
| `placeWidget` | PlaceWidgetUseCase | execute(widget, position, state.layoutState) → 更新 state.widgets, state.layoutState |
| `removeWidget` | RemoveWidgetUseCase | execute(widget, state.layoutState) → 更新 state.widgets |
| `dragStarted` | （無或 StartDragUseCase） | 僅更新 state.dragState |
| `dragMoved` | CanPlaceWidgetUseCase、SwapWidgetUseCase | canPlace \|\| canSwap → 更新 state.dragState.previewPosition, isValidPosition |
| `dragEnded` | SwapWidgetUseCase（優先）、PlaceWidgetUseCase | 若 isValidPosition：先 swapExecute；失敗則 placeExecute；最後清空 dragState |
| `layoutChanged` | LayoutWidgetsUseCase | execute(widgets, ...) → 更新 state.widgets, state.layoutState |

---

## 4. Reducer 邏輯概要

- **Reducer**：`(State, Action) -> (State, Effect<Action>)`
- 所有商業邏輯（碰撞檢測、優先級、放置/移除）皆在 **UseCase** 內執行；Reducer 僅負責呼叫 UseCase、以 Output 更新 State、必要時發送 Effect（如 onLayoutChange 回調）。

---

*章節結束*
