# View 模組職責

## 1. WidgetGridView（主入口）

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Views/WidgetGridView.swift` |
| 類型 | `public struct` |
| 協議 | `View` |
| 可見性 | `public` |

### 職責

| 職責 | 說明 |
|------|------|
| 整合子視圖 | 組合 WidgetCell、GridOverlay、DragPreview |
| 手勢處理 | 處理長按、拖動手勢，發送 Feature Action |
| 狀態綁定 | 訂閱 Store（WidgetGridFeature State），驅動 UI |
| 佈局容器 | 使用 GeometryReader 計算網格尺寸 |
| 回調通知 | 通知主 App Widget 點擊、佈局變化事件（可經 Effect） |

### 禁止事項

| 禁止 | 原因 |
|------|------|
| ❌ 包含佈局計算邏輯 | 應由 UseCase 處理 |
| ❌ 直接修改 Widget 資料 | 應透過發送 Feature Action |
| ❌ 直接呼叫 UseCase | 應由 Feature Reducer 呼叫 UseCase |

### 公開 API

```swift
public struct WidgetGridView: View {
    /// 初始化（TCA Store 驅動）
    /// - Parameter store: WidgetGridFeature 的 Store
    public init(store: StoreOf<WidgetGridFeature>)
}
```

---

## 2. WidgetCell（Widget 單元）

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Views/WidgetCell.swift` |
| 類型 | `internal struct` |
| 協議 | `View` |
| 可見性 | `internal` |

### 職責

| 職責 | 說明 |
|------|------|
| 渲染 Widget | 根據 WidgetType 渲染對應內容 |
| 尺寸適配 | 根據 WidgetSize 調整視覺呈現 |
| 內容截斷 | 處理文字換行和截斷顯示 |
| 樣式套用 | 套用顏色、透明度等樣式 |

### 禁止事項

| 禁止 | 原因 |
|------|------|
| ❌ 處理手勢 | 手勢由 WidgetGridView 統一處理 |
| ❌ 修改 Widget 狀態 | 應透過發送 Feature Action |
| ❌ 直接呼叫 UseCase | 應由 Feature Reducer 呼叫 |

### 內部 API

```swift
internal struct WidgetCell: View {
    let widget: Widget
    let size: CGSize
    
    init(widget: Widget, size: CGSize)
}
```

---

## 3. GridOverlay（網格覆蓋層）

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Views/GridOverlay.swift` |
| 類型 | `internal struct` |
| 協議 | `View` |
| 可見性 | `internal` |

### 職責

| 職責 | 說明 |
|------|------|
| 渲染網格線 | 拖動時顯示 4×2 虛線網格 |
| 標示佔用格子 | 已被佔用的格子顯示半透明遮罩 |
| 顯示放置預覽 | 有效位置綠色、無效位置紅色 |
| 淡入淡出動畫 | 網格線的顯示/隱藏動畫 |

### 禁止事項

| 禁止 | 原因 |
|------|------|
| ❌ 包含碰撞檢測邏輯 | 應由 UseCase 處理 |
| ❌ 判斷有效/無效位置 | 應由 Feature State（CanPlaceWidgetUseCase 結果）提供 |

### 內部 API

```swift
internal struct GridOverlay: View {
    let columns: Int
    let rows: Int
    let cellWidth: CGFloat
    let cellHeight: CGFloat
    let gap: CGFloat
    let occupiedCells: [[String?]]
    let previewPosition: GridPosition?
    let isValidPosition: Bool
    
    init(
        columns: Int,
        rows: Int,
        cellWidth: CGFloat,
        cellHeight: CGFloat,
        gap: CGFloat,
        occupiedCells: [[String?]],
        previewPosition: GridPosition?,
        isValidPosition: Bool
    )
}
```

---

## 4. DragPreview（拖動預覽）

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Views/DragPreview.swift` |
| 類型 | `internal struct` |
| 協議 | `View` |
| 可見性 | `internal` |

### 職責

| 職責 | 說明 |
|------|------|
| 渲染拖動中的 Widget | 縮小 80% + 陰影效果 |
| 跟隨手指位置 | 即時更新位置 |
| 動畫效果 | 拾起/放下的縮放動畫 |

### 禁止事項

| 禁止 | 原因 |
|------|------|
| ❌ 計算吸附位置 | 應由 Feature / UseCase 處理 |
| ❌ 判斷放置有效性 | 應由 CanPlaceWidgetUseCase 處理 |

### 內部 API

```swift
internal struct DragPreview: View {
    let widget: Widget
    let location: CGPoint
    let originalSize: CGSize
    
    init(widget: Widget, location: CGPoint, originalSize: CGSize)
}
```

---

## 5. View 之間的關係圖

```
┌─────────────────────────────────────────────────────────────┐
│                      WidgetGridView                         │
│                         (主入口)                            │
│                                                             │
│  ┌─────────────────────────────────────────────────────┐   │
│  │                     ZStack                           │   │
│  │                                                      │   │
│  │   ┌─────────────┐                                   │   │
│  │   │ GridOverlay │ ← 網格線（僅拖動時顯示）          │   │
│  │   └─────────────┘                                   │   │
│  │                                                      │   │
│  │   ┌─────────────┐ ┌─────────────┐ ┌─────────────┐  │   │
│  │   │ WidgetCell  │ │ WidgetCell  │ │ WidgetCell  │  │   │
│  │   │ (Widget 1)  │ │ (Widget 2)  │ │ (Widget 3)  │  │   │
│  │   └─────────────┘ └─────────────┘ └─────────────┘  │   │
│  │                                                      │   │
│  │   ┌─────────────┐                                   │   │
│  │   │ DragPreview │ ← 拖動中的 Widget（僅拖動時顯示） │   │
│  │   └─────────────┘                                   │   │
│  │                                                      │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

*章節結束*
