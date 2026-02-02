# 添加 Widget 流程

## 1. 流程概述

| 項目 | 值 |
|------|-----|
| 流程名稱 | 添加新 Widget |
| 觸發方式 | 點擊 [+添加] 按鈕 |
| 主要目的 | 在網格中添加新的 Widget |

---

## 2. 序列圖

```mermaid
sequenceDiagram
    actor User
    
    box rgb(240,248,255) View Layer
        participant WGV as WidgetGridView
    end
    
    box rgb(245,245,245) Domain Layer
        participant Feature as WidgetGridFeature
        participant LayoutUC as LayoutWidgetsUseCase
        participant PlaceUC as PlaceWidgetUseCase
    end
    
    Note over User, PlaceUC: 階段 1：檢查空間
    
    User->>WGV: 點擊 [+添加]
    WGV->>Feature: .addWidget(type, size)
    Feature->>LayoutUC: findAvailablePosition(size, layoutState)
    LayoutUC->>LayoutUC: 計算所需格子數、查找可用位置
    
    alt 空間足夠
        LayoutUC-->>Feature: LayoutOutput(availablePosition)
        
        Note over User, PlaceUC: 階段 2：添加 Widget
        
        Feature->>Feature: 建立新 Widget
        Feature->>PlaceUC: execute(widget, position, layoutState)
        PlaceUC->>PlaceUC: 更新佈局
        PlaceUC-->>Feature: PlaceWidgetOutput(placed: true, layoutState)
        Feature->>Feature: 更新 state.widgets
        Feature-->>WGV: State 更新
        WGV->>WGV: 重新渲染
        
    else 空間不足
        LayoutUC-->>Feature: LayoutOutput(noPosition)
        Feature-->>WGV: State 更新（或 Effect 顯示提示）
        WGV->>User: 顯示「空間不足」提示
        Note right of User: 提示用戶縮小或刪除現有 Widget
    end
```

---

## 3. 空間檢測邏輯

```swift
func canAddWidget(type: WidgetType, size: WidgetSize) -> Bool {
    // 1. 計算所需格子數
    let requiredCells = size.cellCount
    
    // 2. 計算剩餘格子數
    let availableCells = 8 - usedCells
    
    // 3. 初步檢查
    guard availableCells >= requiredCells else {
        return false
    }
    
    // 4. 查找可用位置
    return findAvailablePosition(for: size) != nil
}

func findAvailablePosition(for size: WidgetSize) -> GridPosition? {
    // 從左上角開始掃描
    for row in 0...(2 - size.rows) {
        for col in 0...(4 - size.columns) {
            let position = GridPosition(col: col, row: row)
            if canPlaceNewWidget(size: size, at: position) {
                return position
            }
        }
    }
    return nil
}
```

---

## 4. 添加流程細節

### Widget 建立

```swift
func createWidget(type: WidgetType) -> Widget {
    let addOrder = placedWidgets.count
    let priority = type.basePriority - addOrder
    
    return Widget(
        type: type,
        size: type.defaultSize,
        priority: priority,
        addOrder: addOrder
    )
}
```

### 放置位置選擇

```
優先順序：
1. 先找第一行 (row 0) 的空位
2. 再找第二行 (row 1) 的空位
3. 從左到右 (col 0 → 3)
```

---

## 5. 空間不足提示

```
┌─────────────────────────────────────────┐
│                                         │
│  ⚠️ 無法添加 Widget                      │
│                                         │
│  Widget 區域空間不足，請先：             │
│                                         │
│  • 縮小現有 Widget 的尺寸               │
│  • 刪除部分 Widget                      │
│                                         │
│  當前已使用：6/8 格                      │
│  新 Widget 需要：4 格                    │
│                                         │
│              [了解]                     │
│                                         │
└─────────────────────────────────────────┘
```

---

*章節結束*
