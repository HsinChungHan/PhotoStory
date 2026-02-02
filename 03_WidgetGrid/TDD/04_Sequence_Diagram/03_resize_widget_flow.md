# 調整 Widget 尺寸流程

## 1. 序列圖

```mermaid
sequenceDiagram
    actor User
    
    box rgb(240,248,255) View Layer
        participant WGV as WidgetGridView
    end
    
    box rgb(245,245,245) Domain Layer
        participant Feature as WidgetGridFeature
        participant LayoutUC as LayoutWidgetsUseCase
    end
    
    User->>WGV: 選擇新尺寸 (S/M/L/XL)
    WGV->>Feature: .updateSize(widgetId, newSize)
    
    Feature->>LayoutUC: execute(updatedWidgets, constraints)
    LayoutUC->>LayoutUC: 保存舊尺寸、widget.size = newSize
    
    alt 新尺寸較小或相同
        LayoutUC->>LayoutUC: 更新佈局（釋放多餘格子）
        LayoutUC-->>Feature: LayoutWidgetsOutput(placedWidgets, layoutState)
        Feature->>Feature: 更新 state.widgets
        Feature-->>WGV: State 更新（成功）
        
    else 新尺寸較大
        LayoutUC->>LayoutUC: 檢查新位置是否可行
        
        alt 原位置可容納
            LayoutUC->>LayoutUC: 更新佈局（佔用更多格子）
            LayoutUC-->>Feature: LayoutWidgetsOutput(成功)
            Feature-->>WGV: State 更新（成功）
            
        else 原位置無法容納
            LayoutUC->>LayoutUC: 尋找其他可用位置
            
            alt 找到新位置
                LayoutUC->>LayoutUC: 移動到新位置
                LayoutUC-->>Feature: LayoutWidgetsOutput(成功，位置改變)
                Feature-->>WGV: State 更新
                
            else 沒有可用位置
                LayoutUC-->>Feature: LayoutWidgetsOutput(失敗，回滾)
                Feature-->>WGV: State 更新（或 Effect 顯示提示）
                WGV->>User: 顯示「空間不足」提示
            end
        end
    end
```

---

## 2. 尺寸變更邏輯

```swift
func updateSize(widgetId: String, newSize: WidgetSize) -> Bool {
    guard var widget = findWidget(by: widgetId),
          let currentPosition = widget.position else {
        return false
    }
    
    let oldSize = widget.size
    
    // 1. 如果縮小，直接更新
    if newSize.cellCount <= oldSize.cellCount {
        clearGrid(widget: widget)
        widget.size = newSize
        fillGrid(widget: widget, at: currentPosition)
        updateWidget(widget)
        return true
    }
    
    // 2. 如果放大，檢查原位置
    widget.size = newSize
    clearGrid(widget: widget)
    
    if canPlace(widget: widget, at: currentPosition) {
        fillGrid(widget: widget, at: currentPosition)
        updateWidget(widget)
        return true
    }
    
    // 3. 原位置不可行，尋找新位置
    if let newPosition = findAvailablePosition(for: newSize) {
        widget.position = newPosition
        fillGrid(widget: widget, at: newPosition)
        updateWidget(widget)
        return true
    }
    
    // 4. 沒有可用位置，回滾
    widget.size = oldSize
    fillGrid(widget: widget, at: currentPosition)
    return false
}
```

---

*章節結束*
