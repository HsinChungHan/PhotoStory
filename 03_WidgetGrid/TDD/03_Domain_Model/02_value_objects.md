# Value Object 定義

## 1. WidgetSize

### 定義

```swift
public enum WidgetSize: String, CaseIterable, Equatable {
    case small = "S"        // 1×1
    case medium = "M"       // 2×1
    case large = "L"        // 4×1
    case extraLarge = "XL"  // 4×2
}
```

### 屬性對照表

| 尺寸 | 列數 | 行數 | 格子數 | 預估寬度 | 預估高度 |
|------|------|------|--------|----------|----------|
| S (1×1) | 1 | 1 | 1 | ~82pt | 40pt |
| M (2×1) | 2 | 1 | 2 | ~172pt | 40pt |
| L (4×1) | 4 | 1 | 4 | ~351pt | 40pt |
| XL (4×2) | 4 | 2 | 8 | ~351pt | 88pt |

---

## 2. WidgetType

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
}
```

### 類型對照表

| 類型 | 顯示名稱 | 預設尺寸 | 可用尺寸 | 基礎優先級 |
|------|----------|----------|----------|------------|
| `colorPalette` | 色塊條 | L | M, L | 90 |
| `location` | 拍攝地點 | M | S, M, L | 80 |
| `datetime` | 拍攝時間 | M | S, M, L | 80 |
| `cameraInfo` | 相機資訊 | L | S, M, L | 80 |
| `weather` | 拍攝天氣 | S | S, M | 80 |
| `story` | 心情敘述 | L | M, L, XL | 100 |
| `divider` | 分割線 | L | M, L | 80 |

---

## 3. GridPosition

### 定義

```swift
public struct GridPosition: Equatable, Hashable {
    public let col: Int  // 0-3
    public let row: Int  // 0-1
    
    public init(col: Int, row: Int) {
        self.col = max(0, min(col, 3))
        self.row = max(0, min(row, 1))
    }
}
```

### 有效位置範圍

```
    Col 0   Col 1   Col 2   Col 3
   ┌───────┬───────┬───────┬───────┐
Row 0 │ (0,0) │ (1,0) │ (2,0) │ (3,0) │
   ├───────┼───────┼───────┼───────┤
Row 1 │ (0,1) │ (1,1) │ (2,1) │ (3,1) │
   └───────┴───────┴───────┴───────┘
```

---

## 4. LayoutState

### 定義

```swift
public struct LayoutState: Equatable {
    public let grid: [[String?]]         // 4×2 網格
    public let placedWidgets: [Widget]   // 已放置
    public let overflowWidgets: [Widget] // 溢出
    public let usedCells: Int            // 已使用格子數
    
    public static let totalCells = 8
}
```

### 狀態指示器

| 使用量 | 指示器 | 含義 |
|--------|--------|------|
| 0-5 格 | 🟢 | 充足 |
| 6-7 格 | 🟡 | 有限 |
| 8 格 | 🔴 | 已滿 |

---

## 5. WidgetConfig

### 定義

```swift
public struct WidgetConfig: Equatable {
    // Color Palette
    public var colorCount: Int = 5
    public var colorStyle: ColorStyle = .rounded
    public var showHex: Bool = false
    
    // Location
    public var showIcon: Bool = true
    public var showCity: Bool = true
    public var showCountry: Bool = true
    public var showFlag: Bool = true
    public var locationSource: LocationSource = .exif
    
    // DateTime
    public var dateFormat: DateFormat = .chinese
    public var showTime: Bool = true
    public var showWeekday: Bool = true
    
    // Camera
    public var showBrandLogo: Bool = true
    public var showModel: Bool = true
    public var showFocalLength: Bool = true
    public var showAperture: Bool = true
    public var showShutter: Bool = true
    public var showISO: Bool = true
    
    // Story
    public var storyText: String = ""
    public var storyFont: StoryFont = .default
    public var showQuotes: Bool = true
    public var textAlignment: TextAlignment = .leading
    
    // Weather
    public var temperatureUnit: TemperatureUnit = .celsius
    public var showDescription: Bool = true
}
```

### 心情敘述字數限制

| 尺寸 | 行數 | 每行字數 | 總字數上限 |
|------|------|----------|------------|
| M | 1 | ~14 | **15 字** |
| L | 2 | ~28 | **50 字** |
| XL | 4 | ~28 | **100 字** |

---

## 6. WidgetStyle

### 定義

```swift
public struct WidgetStyle: Equatable {
    public var color: String = "#333333"
    public var opacity: Double = 1.0
    
    public init(color: String = "#333333", opacity: Double = 1.0) {
        self.color = color
        self.opacity = max(0, min(opacity, 1))
    }
}
```

---

## 7. Supporting Enums

```swift
public enum ColorStyle: String, Equatable, CaseIterable {
    case square     // 方形
    case rounded    // 圓角
    case circle     // 圓形
}

public enum LocationSource: String, Equatable {
    case exif       // 從照片 EXIF 讀取
    case manual     // 手動輸入
}

public enum DateFormat: String, Equatable, CaseIterable {
    case chinese    // 2025年8月4日
    case dotted     // 2025.08.04
    case english    // Aug 4, 2025
    case slash      // 04/08/2025
}

public enum StoryFont: String, Equatable, CaseIterable {
    case `default`  // 預設字體
    case serif      // 襯線字體
    case handwriting // 手寫字體
}

public enum TemperatureUnit: String, Equatable {
    case celsius    // 攝氏 °C
    case fahrenheit // 華氏 °F
}
```

---

*章節結束*
