# 單元測試案例

## 1. GridLayoutManager 測試

### 1.1 網格初始化

| Test ID | 測試名稱 | 輸入 | 預期結果 |
|---------|----------|------|----------|
| GLM-001 | 初始化空網格 | 無 | grid 為 4×2 全 nil |
| GLM-002 | 初始化時 usedCells | 無 | usedCells = 0 |
| GLM-003 | 初始化時 placedWidgets | 無 | placedWidgets = [] |

### 1.2 碰撞檢測 (canPlace)

| Test ID | 測試名稱 | 輸入 | 預期結果 |
|---------|----------|------|----------|
| GLM-010 | 空網格放置 S Widget | position: (0,0) | true |
| GLM-011 | 空網格放置 L Widget | position: (0,0) | true |
| GLM-012 | 空網格放置 XL Widget | position: (0,0) | true |
| GLM-013 | L Widget 超出右邊界 | position: (1,0), size: L | false |
| GLM-014 | M Widget 超出右邊界 | position: (3,0), size: M | false |
| GLM-015 | XL Widget 超出下邊界 | position: (0,1), size: XL | false |
| GLM-016 | 位置已被佔用 | 目標位置有其他 Widget | false |
| GLM-017 | 部分重疊 | M Widget 與現有 Widget 部分重疊 | false |
| GLM-018 | 自己的位置 | Widget 移動到自己目前的位置 | true |

### 1.3 Widget 放置 (place)

| Test ID | 測試名稱 | 輸入 | 預期結果 |
|---------|----------|------|----------|
| GLM-020 | 放置 S Widget | widget(S) at (0,0) | grid[0][0] = widget.id |
| GLM-021 | 放置 M Widget | widget(M) at (0,0) | grid[0][0..1] = widget.id |
| GLM-022 | 放置 L Widget | widget(L) at (0,0) | grid[0][0..3] = widget.id |
| GLM-023 | 放置 XL Widget | widget(XL) at (0,0) | grid[0..1][0..3] = widget.id |
| GLM-024 | 更新 usedCells | 放置 M Widget | usedCells += 2 |
| GLM-025 | 更新 widget.position | 放置到 (2,1) | widget.position = (2,1) |

### 1.4 Widget 移除 (remove)

| Test ID | 測試名稱 | 輸入 | 預期結果 |
|---------|----------|------|----------|
| GLM-030 | 移除 Widget | 移除已放置的 Widget | grid 對應位置 = nil |
| GLM-031 | 更新 usedCells | 移除 L Widget | usedCells -= 4 |
| GLM-032 | 移除不存在的 Widget | 無效 ID | 無變化 |

### 1.5 優先級計算

| Test ID | 測試名稱 | 輸入 | 預期結果 |
|---------|----------|------|----------|
| GLM-040 | Story 優先級 | type: story | priority = 100 |
| GLM-041 | ColorPalette 優先級 | type: colorPalette | priority = 90 |
| GLM-042 | 其他類型優先級 | type: location, addOrder: 0 | priority = 80 |
| GLM-043 | 加入順序影響 | type: location, addOrder: 2 | priority = 78 |

---

## 2. DragDropManager 測試

### 2.1 拖動狀態

| Test ID | 測試名稱 | 輸入 | 預期結果 |
|---------|----------|------|----------|
| DDM-001 | 開始拖動 | startDrag(widget) | isDragging = true |
| DDM-002 | 設定拖動 Widget | startDrag(widget) | draggingWidget = widget |
| DDM-003 | 顯示網格 | startDrag(widget) | showGrid = true |
| DDM-004 | 結束拖動 | endDrag() | isDragging = false |
| DDM-005 | 隱藏網格 | endDrag() | showGrid = false |

### 2.2 位置吸附 (snapToGrid)

| Test ID | 測試名稱 | 輸入 | 預期結果 |
|---------|----------|------|----------|
| DDM-010 | 吸附到 (0,0) | location 接近左上 | GridPosition(0,0) |
| DDM-011 | 吸附到 (3,1) | location 接近右下 | GridPosition(3,1) |
| DDM-012 | 超出左邊界 | x < 0 | col = 0 |
| DDM-013 | 超出右邊界 | x > maxX | col = 3 |
| DDM-014 | 超出上邊界 | y < 0 | row = 0 |
| DDM-015 | 超出下邊界 | y > maxY | row = 1 |

### 2.3 有效性判斷

| Test ID | 測試名稱 | 輸入 | 預期結果 |
|---------|----------|------|----------|
| DDM-020 | 有效位置 | 空格子 | isValidPosition = true |
| DDM-021 | 無效位置 | 已被佔用 | isValidPosition = false |
| DDM-022 | 預覽位置更新 | 移動到新格子 | previewPosition 更新 |

---

## 3. SwapWidgetUseCase 測試

### 3.1 Swap 規則

| Test ID | 測試名稱 | 輸入 | 預期結果 |
|---------|----------|------|----------|
| SWAP-001 | 同尺寸直接交換 | A、B 同 cellCount，drop 在 B 上 | A→B 位置、B→A 位置 |
| SWAP-002 | A(小) 進 B 空間 | A 1x1、B 2x2，drop 在 B 上 | A 進 B 原空間（最小距離）、B 涵蓋 A 原空間 |
| SWAP-003 | B(大) 涵蓋 A 空間 | 同上 | B 新位置包含 A 原格子 |
| SWAP-004 | 無重疊不 swap | drop 在空格 | swapped = false |
| SWAP-005 | 彈性配對 | A 無法放 B 位置、B 無法放 A 位置 | 找其他合法配對 |

### 3.2 目標偵測

| Test ID | 測試名稱 | 說明 |
|---------|----------|------|
| SWAP-010 | footprint 重疊 | 使用 widget(overlappingPosition:...) 檢查整個 footprint |
| SWAP-011 | effectiveScale 85% | 僅檢查中心 85% 區域 |

---

## 4. Swift 測試程式碼範例

```swift
import XCTest
@testable import PhotoStoryWidgetGrid

final class GridLayoutManagerTests: XCTestCase {
    
    var sut: GridLayoutManager!
    
    override func setUp() {
        super.setUp()
        sut = GridLayoutManager()
    }
    
    override func tearDown() {
        sut = nil
        super.tearDown()
    }
    
    // MARK: - 初始化測試
    
    func test_init_gridIsEmpty() {
        // Given/When
        let grid = sut.grid
        
        // Then
        XCTAssertEqual(grid.count, 2)
        XCTAssertEqual(grid[0].count, 4)
        XCTAssertTrue(grid.flatMap { $0 }.allSatisfy { $0 == nil })
    }
    
    func test_init_usedCellsIsZero() {
        XCTAssertEqual(sut.usedCells, 0)
    }
    
    // MARK: - 碰撞檢測測試
    
    func test_canPlace_emptyGrid_returnsTrue() {
        // Given
        let widget = Widget(type: .location, size: .medium)
        let position = GridPosition(col: 0, row: 0)
        
        // When
        let result = sut.canPlace(widget: widget, at: position)
        
        // Then
        XCTAssertTrue(result)
    }
    
    func test_canPlace_exceedsBoundary_returnsFalse() {
        // Given
        let widget = Widget(type: .colorPalette, size: .large)
        let position = GridPosition(col: 1, row: 0)  // L (4格) 從 col 1 會超出
        
        // When
        let result = sut.canPlace(widget: widget, at: position)
        
        // Then
        XCTAssertFalse(result)
    }
    
    func test_canPlace_positionOccupied_returnsFalse() {
        // Given
        let existingWidget = Widget(type: .location, size: .medium)
        let newWidget = Widget(type: .datetime, size: .medium)
        sut.place(widget: existingWidget, at: GridPosition(col: 0, row: 0))
        
        // When
        let result = sut.canPlace(widget: newWidget, at: GridPosition(col: 0, row: 0))
        
        // Then
        XCTAssertFalse(result)
    }
    
    // MARK: - 放置測試
    
    func test_place_updatesGrid() {
        // Given
        let widget = Widget(type: .location, size: .medium)
        let position = GridPosition(col: 0, row: 0)
        
        // When
        sut.place(widget: widget, at: position)
        
        // Then
        XCTAssertEqual(sut.grid[0][0], widget.id)
        XCTAssertEqual(sut.grid[0][1], widget.id)
    }
    
    func test_place_updatesUsedCells() {
        // Given
        let widget = Widget(type: .colorPalette, size: .large)
        
        // When
        sut.place(widget: widget, at: GridPosition(col: 0, row: 0))
        
        // Then
        XCTAssertEqual(sut.usedCells, 4)
    }
    
    // MARK: - 優先級測試
    
    func test_priority_storyHasHighest() {
        // Given
        let story = Widget(type: .story)
        let colorPalette = Widget(type: .colorPalette)
        let location = Widget(type: .location)
        
        // Then
        XCTAssertGreaterThan(story.type.basePriority, colorPalette.type.basePriority)
        XCTAssertGreaterThan(colorPalette.type.basePriority, location.type.basePriority)
    }
}
```

---

*章節結束*
