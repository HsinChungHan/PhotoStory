# Entity 定義

## 1. Widget Entity

### 概述

`Widget` 是本 Package 的核心實體，代表一個可放置在網格中的 Widget 元素。

### Swift 定義

```swift
/// Widget 實體
/// - 有唯一識別碼 (id)
/// - 狀態可變 (size, enabled, position 等)
/// - 透過 id 比較相等性
public struct Widget: Identifiable, Equatable {
    
    // ════════════════════════════════════════════════════════════════
    // MARK: - Identification
    // ════════════════════════════════════════════════════════════════
    
    /// 唯一識別碼
    public let id: String
    
    // ════════════════════════════════════════════════════════════════
    // MARK: - Core Properties
    // ════════════════════════════════════════════════════════════════
    
    /// Widget 類型（不可變）
    public let type: WidgetType
    
    /// Widget 尺寸（可變）
    public var size: WidgetSize
    
    /// 是否啟用/顯示（可變）
    public var enabled: Bool
    
    // ════════════════════════════════════════════════════════════════
    // MARK: - Priority
    // ════════════════════════════════════════════════════════════════
    
    /// 計算後的優先級
    public var priority: Int
    
    /// 加入順序
    public var addOrder: Int
    
    // ════════════════════════════════════════════════════════════════
    // MARK: - Layout
    // ════════════════════════════════════════════════════════════════
    
    /// 在網格中的位置（可為 nil，表示尚未放置或被隱藏）
    public var position: GridPosition?
    
    // ════════════════════════════════════════════════════════════════
    // MARK: - Configuration
    // ════════════════════════════════════════════════════════════════
    
    /// Widget 特定配置
    public var config: WidgetConfig
    
    // ════════════════════════════════════════════════════════════════
    // MARK: - Style
    // ════════════════════════════════════════════════════════════════
    
    /// 樣式設定
    public var style: WidgetStyle
    
    // ════════════════════════════════════════════════════════════════
    // MARK: - Initialization
    // ════════════════════════════════════════════════════════════════
    
    public init(
        id: String = UUID().uuidString,
        type: WidgetType,
        size: WidgetSize? = nil,
        enabled: Bool = true,
        priority: Int = 0,
        addOrder: Int = 0,
        position: GridPosition? = nil,
        config: WidgetConfig = .init(),
        style: WidgetStyle = .init()
    ) {
        self.id = id
        self.type = type
        self.size = size ?? type.defaultSize
        self.enabled = enabled
        self.priority = priority
        self.addOrder = addOrder
        self.position = position
        self.config = config
        self.style = style
    }
    
    // ════════════════════════════════════════════════════════════════
    // MARK: - Equatable
    // ════════════════════════════════════════════════════════════════
    
    /// 透過 id 比較相等性
    public static func == (lhs: Widget, rhs: Widget) -> Bool {
        lhs.id == rhs.id
    }
}
```

### 屬性說明

| 屬性 | 類型 | 可變 | 說明 |
|------|------|------|------|
| `id` | `String` | ❌ 不可變 | 唯一識別碼，預設使用 UUID |
| `type` | `WidgetType` | ❌ 不可變 | Widget 類型，建立後不可更改 |
| `size` | `WidgetSize` | ✅ 可變 | 尺寸，用戶可調整 |
| `enabled` | `Bool` | ✅ 可變 | 是否顯示 |
| `priority` | `Int` | ✅ 可變 | 優先級，由系統計算 |
| `addOrder` | `Int` | ✅ 可變 | 加入順序，用於優先級計算 |
| `position` | `GridPosition?` | ✅ 可變 | 網格位置，可為 nil |
| `config` | `WidgetConfig` | ✅ 可變 | Widget 配置 |
| `style` | `WidgetStyle` | ✅ 可變 | 樣式設定 |

### 使用範例

```swift
// 建立一個色塊條 Widget
let colorPalette = Widget(
    type: .colorPalette,
    config: WidgetConfig(colorCount: 5, colorStyle: .rounded)
)

// 建立一個心情敘述 Widget
let story = Widget(
    type: .story,
    size: .large,
    config: WidgetConfig(storyText: "那天下午，陽光特別溫柔...")
)

// 更新 Widget 尺寸
var widget = Widget(type: .location)
widget.size = .large

// 隱藏 Widget
widget.enabled = false
widget.position = nil
```

---

## 2. Entity 設計原則

### 為什麼 Widget 是 Entity？

| 判斷依據 | Widget 是否符合 |
|----------|-----------------|
| 有唯一識別碼？ | ✅ 有 `id` |
| 需要追蹤狀態變化？ | ✅ size、enabled、position 都會變 |
| 屬性會被修改？ | ✅ 可變屬性多 |
| 業務語意上是「一個東西」？ | ✅ 是「一個 Widget」 |
| 需要透過 ID 查找？ | ✅ 需要 |

### Entity vs Value Object

| 特性 | Entity (Widget) | Value Object (GridPosition) |
|------|-----------------|---------------------------|
| 唯一識別碼 | ✅ 有 | ❌ 無 |
| 相等性比較 | 透過 ID | 透過值 |
| 可變性 | 部分可變 | 完全不可變 |
| 生命週期 | 獨立存在 | 依附於 Entity |

---

*章節結束*
