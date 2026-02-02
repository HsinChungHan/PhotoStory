# Domain Model 模組職責

## 1. Widget（Widget 實體）

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Models/Widget.swift` |
| 類型 | `public struct` |
| 協議 | `Identifiable`, `Equatable` |
| 分類 | Entity（有唯一識別碼） |
| 可見性 | `public` |

### 職責

| 職責 | 說明 |
|------|------|
| 儲存 Widget 資料 | 包含 ID、類型、尺寸、位置等 |
| 唯一識別 | 透過 `id` 識別不同 Widget |
| 相等性比較 | 透過 `id` 比較是否為同一 Widget |

### 定義

```swift
public struct Widget: Identifiable, Equatable {
    // MARK: - Identification
    public let id: String
    
    // MARK: - Core Properties
    public let type: WidgetType
    public var size: WidgetSize
    public var enabled: Bool
    
    // MARK: - Priority
    public var priority: Int
    public var addOrder: Int
    
    // MARK: - Layout (由 Manager 計算)
    public var position: GridPosition?
    
    // MARK: - Configuration
    public var config: WidgetConfig
    
    // MARK: - Style
    public var style: WidgetStyle
    
    // MARK: - Initialization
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
    )
    
    // MARK: - Equatable
    public static func == (lhs: Widget, rhs: Widget) -> Bool {
        lhs.id == rhs.id
    }
}

public struct WidgetStyle: Equatable {
    public var color: String
    public var opacity: Double
    
    public init(color: String = "#333333", opacity: Double = 1.0)
}
```

---

## 2. WidgetType（Widget 類型）

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Models/WidgetType.swift` |
| 類型 | `public enum` |
| 協議 | `String`, `CaseIterable`, `Equatable` |
| 分類 | Value Object |
| 可見性 | `public` |

### 定義

```swift
public enum WidgetType: String, CaseIterable, Equatable {
    case colorPalette = "color_palette"
    case location = "location"
    case datetime = "datetime"
    case cameraInfo = "camera_info"
    case weather = "weather"
    case story = "story"
    case divider = "divider"
    
    // MARK: - Display Properties
    
    /// 顯示名稱
    public var displayName: String {
        switch self {
        case .colorPalette: return "色塊條"
        case .location: return "拍攝地點"
        case .datetime: return "拍攝時間"
        case .cameraInfo: return "相機資訊"
        case .weather: return "拍攝天氣"
        case .story: return "心情敘述"
        case .divider: return "分割線"
        }
    }
    
    /// 圖示
    public var icon: String {
        switch self {
        case .colorPalette: return "paintpalette"
        case .location: return "location"
        case .datetime: return "calendar"
        case .cameraInfo: return "camera"
        case .weather: return "sun.max"
        case .story: return "text.quote"
        case .divider: return "minus"
        }
    }
    
    /// 可用尺寸
    public var availableSizes: [WidgetSize] {
        switch self {
        case .colorPalette: return [.medium, .large]
        case .location: return [.small, .medium, .large]
        case .datetime: return [.small, .medium, .large]
        case .cameraInfo: return [.small, .medium, .large]
        case .weather: return [.small, .medium]
        case .story: return [.medium, .large, .extraLarge]
        case .divider: return [.medium, .large]
        }
    }
    
    /// 預設尺寸
    public var defaultSize: WidgetSize {
        switch self {
        case .colorPalette: return .large
        case .location: return .medium
        case .datetime: return .medium
        case .cameraInfo: return .large
        case .weather: return .small
        case .story: return .large
        case .divider: return .large
        }
    }
    
    /// 基礎優先級
    public var basePriority: Int {
        switch self {
        case .story: return 100
        case .colorPalette: return 90
        default: return 80
        }
    }
}
```

---

## 3. WidgetSize（Widget 尺寸）

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Models/WidgetSize.swift` |
| 類型 | `public enum` |
| 協議 | `String`, `CaseIterable`, `Equatable` |
| 分類 | Value Object |
| 可見性 | `public` |

### 定義

```swift
public enum WidgetSize: String, CaseIterable, Equatable {
    case small = "S"        // 1×1
    case medium = "M"       // 2×1
    case large = "L"        // 4×1
    case extraLarge = "XL"  // 4×2
    
    // MARK: - Grid Properties
    
    /// 佔用列數
    public var columns: Int {
        switch self {
        case .small: return 1
        case .medium: return 2
        case .large, .extraLarge: return 4
        }
    }
    
    /// 佔用行數
    public var rows: Int {
        switch self {
        case .small, .medium, .large: return 1
        case .extraLarge: return 2
        }
    }
    
    /// 佔用格子數
    public var cellCount: Int {
        columns * rows
    }
    
    // MARK: - Display Properties
    
    /// 顯示名稱
    public var displayName: String {
        switch self {
        case .small: return "小 (1×1)"
        case .medium: return "中 (2×1)"
        case .large: return "大 (4×1)"
        case .extraLarge: return "特大 (4×2)"
        }
    }
    
    /// 簡短名稱
    public var shortName: String {
        rawValue
    }
}
```

---

## 4. GridPosition（網格位置）

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Models/GridPosition.swift` |
| 類型 | `public struct` |
| 協議 | `Equatable`, `Hashable` |
| 分類 | Value Object |
| 可見性 | `public` |

### 定義

```swift
public struct GridPosition: Equatable, Hashable {
    /// 列索引 (0-3)
    public let col: Int
    
    /// 行索引 (0-1)
    public let row: Int
    
    // MARK: - Initialization
    
    public init(col: Int, row: Int) {
        self.col = max(0, min(col, 3))
        self.row = max(0, min(row, 1))
    }
    
    // MARK: - Validation
    
    /// 是否為有效位置
    public var isValid: Bool {
        col >= 0 && col <= 3 && row >= 0 && row <= 1
    }
    
    // MARK: - Factory
    
    /// 原點位置 (0, 0)
    public static let origin = GridPosition(col: 0, row: 0)
}
```

---

## 5. LayoutState（佈局狀態）

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Models/LayoutState.swift` |
| 類型 | `public struct` |
| 協議 | `Equatable` |
| 分類 | Value Object (Snapshot) |
| 可見性 | `public` |

### 定義

```swift
public struct LayoutState: Equatable {
    /// 網格佔用狀態 (4×2)
    public let grid: [[String?]]
    
    /// 已放置的 Widget
    public let placedWidgets: [Widget]
    
    /// 溢出的 Widget
    public let overflowWidgets: [Widget]
    
    /// 已使用格子數
    public let usedCells: Int
    
    /// 總格子數
    public static let totalCells = 8
    
    // MARK: - Computed Properties
    
    /// 剩餘格子數
    public var availableCells: Int {
        Self.totalCells - usedCells
    }
    
    /// 使用率
    public var usageRate: Double {
        Double(usedCells) / Double(Self.totalCells)
    }
    
    /// 狀態指示（🟢/🟡/🔴）
    public var statusIndicator: String {
        switch usedCells {
        case 0...5: return "🟢"
        case 6...7: return "🟡"
        default: return "🔴"
        }
    }
    
    // MARK: - Initialization
    
    public init(
        grid: [[String?]],
        placedWidgets: [Widget],
        overflowWidgets: [Widget]
    ) {
        self.grid = grid
        self.placedWidgets = placedWidgets
        self.overflowWidgets = overflowWidgets
        self.usedCells = grid.flatMap { $0 }.compactMap { $0 }.count
    }
}
```

---

## 6. WidgetConfig（Widget 配置）

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Models/WidgetConfig.swift` |
| 類型 | `public struct` |
| 協議 | `Equatable` |
| 分類 | Value Object |
| 可見性 | `public` |

### 定義

```swift
public struct WidgetConfig: Equatable {
    // MARK: - Color Palette Config
    public var colorCount: Int
    public var colorStyle: ColorStyle
    public var showHex: Bool
    
    // MARK: - Location Config
    public var showIcon: Bool
    public var showCity: Bool
    public var showCountry: Bool
    public var showFlag: Bool
    public var locationSource: LocationSource
    
    // MARK: - DateTime Config
    public var dateFormat: DateFormat
    public var showTime: Bool
    public var showWeekday: Bool
    
    // MARK: - Camera Config
    public var showBrandLogo: Bool
    public var showModel: Bool
    public var showLens: Bool
    public var showFocalLength: Bool
    public var showAperture: Bool
    public var showShutter: Bool
    public var showISO: Bool
    
    // MARK: - Story Config
    public var storyText: String
    public var storyFont: StoryFont
    public var showQuotes: Bool
    public var textAlignment: TextAlignment
    
    // MARK: - Weather Config
    public var temperatureUnit: TemperatureUnit
    public var showDescription: Bool
    
    // MARK: - Default Initialization
    public init()
}

// MARK: - Supporting Types

public enum ColorStyle: String, Equatable {
    case square, rounded, circle
}

public enum LocationSource: String, Equatable {
    case exif, manual
}

public enum DateFormat: String, Equatable {
    case chinese      // 2025年8月4日
    case dotted       // 2025.08.04
    case english      // Aug 4, 2025
    case slash        // 04/08/2025
}

public enum StoryFont: String, Equatable {
    case `default`, serif, handwriting
}

public enum TemperatureUnit: String, Equatable {
    case celsius, fahrenheit
}
```

---

## 7. Model 關係圖

```mermaid
classDiagram
    class Widget {
        +String id
        +WidgetType type
        +WidgetSize size
        +Bool enabled
        +Int priority
        +Int addOrder
        +GridPosition? position
        +WidgetConfig config
        +WidgetStyle style
    }
    
    class WidgetType {
        <<enumeration>>
        colorPalette
        location
        datetime
        cameraInfo
        weather
        story
        divider
    }
    
    class WidgetSize {
        <<enumeration>>
        small
        medium
        large
        extraLarge
        +Int columns
        +Int rows
        +Int cellCount
    }
    
    class GridPosition {
        +Int col
        +Int row
        +Bool isValid
    }
    
    class WidgetConfig {
        +Int colorCount
        +String storyText
        ...
    }
    
    class WidgetStyle {
        +String color
        +Double opacity
    }
    
    class LayoutState {
        +String?[][] grid
        +Widget[] placedWidgets
        +Widget[] overflowWidgets
        +Int usedCells
    }
    
    Widget --> WidgetType : has type
    Widget --> WidgetSize : has size
    Widget --> GridPosition : has position
    Widget --> WidgetConfig : has config
    Widget --> WidgetStyle : has style
    LayoutState --> Widget : contains
```

---

*章節結束*
