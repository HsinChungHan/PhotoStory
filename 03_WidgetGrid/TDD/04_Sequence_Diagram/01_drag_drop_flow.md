# 拖放定位流程

## 1. 流程概述

| 項目 | 值 |
|------|-----|
| 流程名稱 | Widget 拖放定位 |
| 觸發方式 | 長按 Widget 0.3 秒 |
| 主要目的 | 讓用戶自由決定 Widget 在網格中的位置 |

---

## 2. 序列圖（Clean + TCA：View → Feature → UseCase）

```mermaid
sequenceDiagram
    actor User
    
    box rgb(240,248,255) View Layer
        participant WGV as WidgetGridView
        participant GO as GridOverlay
        participant DP as DragPreview
    end
    
    box rgb(245,245,245) Domain Layer
        participant Feature as WidgetGridFeature
        participant CanPlace as CanPlaceWidgetUseCase
        participant Swap as SwapWidgetUseCase
        participant Place as PlaceWidgetUseCase
    end
    
    Note over User, Place: 階段 1：開始拖動
    
    User->>WGV: 長按 Widget (0.3s)
    WGV->>Feature: .dragStarted(widget)
    Feature->>Feature: 更新 state.dragState
    Feature-->>WGV: State 更新
    WGV->>GO: 顯示網格線
    WGV->>DP: 顯示拖動預覽
    
    Note over User, Place: 階段 2：拖動中
    
    loop 手指移動
        User->>WGV: 拖動 (x, y)
        WGV->>Feature: .dragMoved(position)
        Feature->>CanPlace: execute(widget, position, layoutState)
        CanPlace->>CanPlace: 邊界與碰撞檢查
        Feature->>Swap: canSwap(dragging, position, layoutState)
        Swap->>Swap: 檢查 footprint 重疊、可交換配對
        
        alt canPlace 或 canSwap 任一為 true
            Feature->>Feature: state.dragState.previewPosition = position, isValidPosition = true
        else 皆無效
            Feature->>Feature: state.dragState.isValidPosition = false
        end
        
        Feature-->>WGV: State 更新
        WGV->>GO: 更新預覽顏色（綠/紅）
        WGV->>DP: 更新位置
    end
    
    Note over User, Place: 階段 3：結束拖動
    
    User->>WGV: 放開手指
    WGV->>Feature: .dragEnded(position)
    
    alt 最終位置有效
        Feature->>Swap: execute(dragging, position, layoutState)
        Swap->>Swap: A(小)進B空間、B(大)涵蓋A空間
        alt swap 成功
            Swap-->>Feature: SwapWidgetOutput(swapped: true, updatedLayout)
            Feature->>Feature: 更新 state.widgets, state.layoutState, 清空 dragState
        else swap 失敗
            Swap-->>Feature: SwapWidgetOutput(swapped: false)
            Feature->>Place: execute(widget, position, layoutState)
            Place-->>Feature: PlaceWidgetOutput(placed: true, layoutState)
            Feature->>Feature: 更新 state.widgets, state.layoutState, 清空 dragState
        end
    else 最終位置無效
        Feature->>Feature: 清空 dragState（不呼叫 Place）
        Note right of WGV: Widget 動畫彈回原位
    end
    
    Feature-->>WGV: State 更新
    WGV->>GO: 隱藏網格線
    WGV->>DP: 隱藏拖動預覽
```

---

## 3. 分階段說明

### 階段 1：開始拖動

| 步驟 | 動作 | 說明 |
|------|------|------|
| 1 | 用戶長按 Widget | 觸發時間 0.3 秒 |
| 2 | View 發送 `.dragStarted(widget)` | Feature 更新 state.dragState |
| 3 | 顯示網格線 | Canvas 顯示 4×2 虛線網格 |
| 4 | 顯示拖動預覽 | Widget 縮小 80% + 陰影 |

### 階段 2：拖動中

| 步驟 | 動作 | 說明 |
|------|------|------|
| 1 | View 發送 `.dragMoved(position)` | Feature 呼叫 CanPlaceWidgetUseCase |
| 2 | 吸附到網格 | 由 Feature 或 UseCase 計算 GridPosition |
| 3 | 檢查有效性 | CanPlaceWidgetUseCase 邊界與碰撞檢查 |
| 4 | 更新預覽狀態 | Feature 更新 state.dragState；綠色（有效）或紅色（無效） |

### 階段 3：結束拖動

| 步驟 | 動作 | 說明 |
|------|------|------|
| 1 | 用戶放開手指 | View 發送 `.dragEnded(position)` |
| 2 | 判斷最終位置 | 有效則 Feature 呼叫 PlaceWidgetUseCase |
| 3 | 更新網格狀態 | UseCase 回傳 Output，Feature 更新 state.widgets |
| 4 | 隱藏網格線和預覽 | Feature 清空 state.dragState |

---

## 4. 碰撞檢測邏輯（CanPlaceWidgetUseCase）

```swift
// CanPlaceWidgetUseCase 內
func execute(widget: Widget, position: GridPosition, layoutState: LayoutState) -> CanPlaceWidgetOutput {
    let size = widget.size
    
    // 1. 邊界檢查
    guard position.col + size.columns <= 4,
          position.row + size.rows <= 2 else {
        return CanPlaceWidgetOutput(canPlace: false)
    }
    
    // 2. 碰撞檢查
    for r in position.row..<(position.row + size.rows) {
        for c in position.col..<(position.col + size.columns) {
            if let occupiedId = layoutState.grid[r][c], occupiedId != widget.id {
                return CanPlaceWidgetOutput(canPlace: false)  // 被其他 Widget 佔用
            }
        }
    }
    
    return CanPlaceWidgetOutput(canPlace: true)
}
```

---

## 5. 位置吸附邏輯（Feature 或 UseCase）

```swift
func snapToGrid(
    location: CGPoint,
    cellWidth: CGFloat,
    cellHeight: CGFloat,
    gap: CGFloat
) -> GridPosition {
    // 計算最近的格子
    let col = Int(round(location.x / (cellWidth + gap)))
    let row = Int(round(location.y / (cellHeight + gap)))
    
    // 限制在有效範圍內
    return GridPosition(
        col: max(0, min(col, 3)),
        row: max(0, min(row, 1))
    )
}
```

---

## 6. 視覺狀態對照

| 狀態 | 網格線 | 預覽位置 | 顏色 |
|------|--------|----------|------|
| 未拖動 | 隱藏 | 無 | - |
| 拖動中 - 有效位置 | 顯示 | 目標格子 | 🟢 綠色 |
| 拖動中 - 無效位置 | 顯示 | 目標格子 | 🔴 紅色 + 🚫 |
| 放置成功 | 隱藏 | 無 | - |
| 放置失敗 | 隱藏 | 無 | - （彈回原位） |

---

## 7. 動畫規格

| 動畫 | 時長 | Easing | 說明 |
|------|------|--------|------|
| 網格線淡入 | 0.2s | easeInOut | 長按觸發後顯示 |
| 網格線淡出 | 0.2s | easeInOut | 放開後隱藏 |
| Widget 縮小 | 0.15s | spring | 拾起時縮小至 80% |
| Widget 放置 | 0.3s | spring | 放置到新位置 |
| Widget 彈回 | 0.3s | spring | 無效位置彈回原位 |

---

*章節結束*
