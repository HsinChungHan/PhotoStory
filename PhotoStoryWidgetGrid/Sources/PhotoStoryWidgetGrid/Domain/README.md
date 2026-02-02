# Domain Layer

依 TDD 文件 `03_WidgetGrid/TDD/02_Module_Responsibility/02_feature_and_usecase.md` 與 `06_Feature_State_Action_TCA/01_feature_state_action.md` 實作。

## WidgetGridFeature (TCA Reducer)

| 項目 | 說明 |
|------|------|
| **State** | widgets, dragState, layoutState |
| **Action** | placeWidget, removeWidget, dragStarted, dragMoved, dragEnded, layoutChanged, updateSize, hideWidget, showWidget |
| **Reducer** | 依 Action 呼叫對應 UseCase，以 Output 更新 State |

檔案：`Domain/WidgetGridFeature/WidgetGridFeature.swift`、`DragState.swift`

## Use Cases

| Use Case | 職責 | Input | Output |
|----------|------|-------|--------|
| **CanPlaceWidgetUseCase** | 檢查是否可放置（邊界、碰撞） | widget, position, currentLayout, excludingWidgetId? | CanPlaceWidgetOutput(canPlace) |
| **PlaceWidgetUseCase** | 放置 Widget 到指定位置 | widget, position, currentLayout | PlaceWidgetOutput(placed, updatedLayout?) |
| **RemoveWidgetUseCase** | 從佈局移除 Widget | widget, currentLayout | RemoveWidgetOutput(updatedLayout) |
| **LayoutWidgetsUseCase** | 依優先級重排（放置/溢出） | widgets | LayoutWidgetsOutput(placedWidgets, overflowWidgets, layoutState) |

## 設計原則

- **純函數**：Use Case 僅依賴 Input，回傳 Output；不依賴 UI、ObservableObject。
- **不可變**：LayoutState 為不可變；更新時建立新實例。
- **TDD**：測試位於 `Tests/PhotoStoryWidgetGridTests/Domain/`。

## 測試

在 Xcode 中對 Package 執行 Test（⌘U），或：

```bash
cd PhotoStoryWidgetGrid && swift test --filter Domain
```
