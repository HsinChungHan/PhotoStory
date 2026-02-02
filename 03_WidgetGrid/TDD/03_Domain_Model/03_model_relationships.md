# Model 關係圖

## 1. 語意化關係圖

```
┌─────────────────────────────────────────────────────────────────────────┐
│                                                                         │
│                            Widget                                       │
│                              │                                          │
│          ┌──────────────────┼──────────────────┐                       │
│          │                  │                  │                       │
│          ▼                  ▼                  ▼                       │
│    ┌───────────┐     ┌───────────┐     ┌───────────┐                  │
│    │WidgetType │     │WidgetSize │     │GridPosition│                  │
│    │  (類型)   │     │  (尺寸)   │     │  (位置)   │                  │
│    └───────────┘     └───────────┘     └───────────┘                  │
│                                                                         │
│          ┌──────────────────┴──────────────────┐                       │
│          │                                      │                       │
│          ▼                                      ▼                       │
│    ┌───────────┐                         ┌───────────┐                 │
│    │WidgetConfig│                         │WidgetStyle│                 │
│    │  (配置)   │                         │  (樣式)   │                 │
│    └───────────┘                         └───────────┘                 │
│          │                                                              │
│          ▼                                                              │
│    ┌───────────┐                                                       │
│    │Supporting │                                                       │
│    │  Enums   │                                                       │
│    │ColorStyle │                                                       │
│    │DateFormat │                                                       │
│    │StoryFont  │                                                       │
│    │...        │                                                       │
│    └───────────┘                                                       │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 2. UML 類別圖

```mermaid
classDiagram
    class Widget {
        <<Entity>>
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
        <<Enumeration>>
        colorPalette
        location
        datetime
        cameraInfo
        weather
        story
        divider
        +String displayName
        +String icon
        +WidgetSize[] availableSizes
        +WidgetSize defaultSize
        +Int basePriority
    }
    
    class WidgetSize {
        <<Enumeration>>
        small
        medium
        large
        extraLarge
        +Int columns
        +Int rows
        +Int cellCount
    }
    
    class GridPosition {
        <<ValueObject>>
        +Int col
        +Int row
        +Bool isValid
    }
    
    class WidgetConfig {
        <<ValueObject>>
        +Int colorCount
        +ColorStyle colorStyle
        +Bool showIcon
        +String storyText
        ...
    }
    
    class WidgetStyle {
        <<ValueObject>>
        +String color
        +Double opacity
    }
    
    class LayoutState {
        <<ValueObject>>
        +String?[][] grid
        +Widget[] placedWidgets
        +Widget[] overflowWidgets
        +Int usedCells
        +Int availableCells
        +String statusIndicator
    }
    
    Widget "1" --> "1" WidgetType : has type
    Widget "1" --> "1" WidgetSize : has size
    Widget "1" --> "0..1" GridPosition : has position
    Widget "1" --> "1" WidgetConfig : has config
    Widget "1" --> "1" WidgetStyle : has style
    
    LayoutState "1" --> "*" Widget : contains placed
    LayoutState "1" --> "*" Widget : contains overflow
```

---

## 3. 關係說明表

| 來源 | 目標 | 關係類型 | 說明 |
|------|------|----------|------|
| Widget | WidgetType | Composition | Widget 必須有類型，類型不可變 |
| Widget | WidgetSize | Association | Widget 有尺寸，尺寸可變 |
| Widget | GridPosition | Association (Optional) | Widget 可能有位置（隱藏時無） |
| Widget | WidgetConfig | Composition | Widget 必須有配置 |
| Widget | WidgetStyle | Composition | Widget 必須有樣式 |
| LayoutState | Widget | Aggregation | LayoutState 包含 Widget 列表 |

---

## 4. Manager 與 Model 的關係

```
┌─────────────────────────────────────────────────────────────────────────┐
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                       GridLayoutManager                          │   │
│  │                                                                  │   │
│  │  @Published var grid: [[String?]]      ◄───── Widget.id         │   │
│  │  @Published var placedWidgets: [Widget]                         │   │
│  │  @Published var overflowWidgets: [Widget]                       │   │
│  │                                                                  │   │
│  │  func canPlace(widget: Widget, at: GridPosition) -> Bool        │   │
│  │       ↓                                                          │   │
│  │       使用 Widget.size.columns, Widget.size.rows                │   │
│  │       使用 GridPosition.col, GridPosition.row                   │   │
│  │                                                                  │   │
│  │  func place(widget: Widget, at: GridPosition)                   │   │
│  │       ↓                                                          │   │
│  │       更新 grid[][] = Widget.id                                 │   │
│  │       更新 widget.position = GridPosition                       │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                       DragDropManager                            │   │
│  │                                                                  │   │
│  │  @Published var draggingWidget: Widget?                         │   │
│  │  @Published var previewPosition: GridPosition?                  │   │
│  │                                                                  │   │
│  │  func snapToGrid(location: CGPoint) -> GridPosition             │   │
│  │       ↓                                                          │   │
│  │       回傳 GridPosition(col:, row:)                             │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

*章節結束*
