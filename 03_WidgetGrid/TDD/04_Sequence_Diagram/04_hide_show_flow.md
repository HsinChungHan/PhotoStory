# 隱藏/顯示 Widget 流程

## 1. 隱藏流程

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
    
    User->>WGV: 點擊 👁️ 隱藏
    WGV->>Feature: .hideWidget(widget)
    Feature->>LayoutUC: execute(hide: widget, layoutState)
    LayoutUC->>LayoutUC: widget.isHidden = true, 釋放格子
    LayoutUC-->>Feature: LayoutWidgetsOutput(updatedLayout)
    Feature->>Feature: 更新 state.widgets
    Feature-->>WGV: State 更新
    
    Note right of WGV: 格子空間釋放<br>其他 Widget 可使用
```

---

## 2. 顯示流程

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
    
    User->>WGV: 點擊 👁️ 顯示
    WGV->>Feature: .showWidget(widget)
    Feature->>LayoutUC: execute(show: widget, layoutState)
    LayoutUC->>LayoutUC: findAvailablePosition(widget.size)
    
    alt 找到可用位置
        LayoutUC->>LayoutUC: widget.isHidden = false, position = newPosition, fillGrid
        LayoutUC-->>Feature: LayoutWidgetsOutput(成功)
        Feature->>Feature: 更新 state.widgets
        Feature-->>WGV: State 更新
        WGV->>WGV: Widget 出現在新位置
        
    else 沒有可用位置
        LayoutUC-->>Feature: LayoutWidgetsOutput(失敗)
        Feature-->>WGV: State 更新（或 Effect 顯示提示）
        WGV->>User: 顯示「空間不足」提示
        Note right of User: Widget 保持隱藏狀態
    end
```

---

## 3. 實作邏輯

```swift
func hide(widget: Widget) {
    guard var w = findWidget(by: widget.id) else { return }
    
    w.enabled = false
    clearGrid(widget: w)
    w.position = nil
    updateWidget(w)
}

func show(widget: Widget) -> Bool {
    guard var w = findWidget(by: widget.id),
          !w.enabled else { return false }
    
    // 尋找可用位置
    guard let position = findAvailablePosition(for: w.size) else {
        return false  // 空間不足
    }
    
    w.enabled = true
    w.position = position
    fillGrid(widget: w, at: position)
    updateWidget(w)
    return true
}
```

---

## 4. 重要規則

| 規則 | 說明 |
|------|------|
| 隱藏時釋放空間 | `position = nil`，格子可被其他 Widget 使用 |
| 顯示時重新找位置 | 不保證回到原位置 |
| 空間不足時無法顯示 | 提示用戶，保持隱藏狀態 |

---

*章節結束*
