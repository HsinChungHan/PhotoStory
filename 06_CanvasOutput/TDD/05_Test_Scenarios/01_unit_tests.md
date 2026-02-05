# 單元測試案例

## 1. GetGridDimensionsUseCase 測試

### 1.1 Grid 維度查表

| Test ID | 測試名稱 | 輸入 | 預期結果 |
|---------|----------|------|----------|
| GGD-001 | 豎向 Canvas + 橫向照片 | canvas: .vertical, photo: .horizontal | totalCols=6, totalRows=6, photoCols=6, photoRows=4 |
| GGD-002 | 豎向 Canvas + 豎向照片 | canvas: .vertical, photo: .vertical | totalCols=6, totalRows=8, photoCols=6, photoRows=6 |
| GGD-003 | 橫向 Canvas + 橫向照片 | canvas: .horizontal, photo: .horizontal | totalCols=6, totalRows=4, photoCols=6, photoRows=4 |
| GGD-004 | 橫向 Canvas + 豎向照片 | canvas: .horizontal, photo: .vertical | totalCols=6, totalRows=6, photoCols=4, photoRows=6 |

### 1.2 照片區比例驗證

| Test ID | 測試名稱 | 輸入 | 預期結果 |
|---------|----------|------|----------|
| GGD-010 | 照片區 aspect 正確（橫向照片） | photo: .horizontal | photoRegionAspect = 3/2 |
| GGD-011 | 照片區 aspect 正確（豎向照片） | photo: .vertical | photoRegionAspect = 2/3 |

---

## 2. ComputeOutputStrategyUseCase 測試

### 2.1 直接等比縮放

| Test ID | 測試名稱 | 輸入 | 預期結果 |
|---------|----------|------|----------|
| COS-001 | Canvas 豎向 + 4×6（同 2:3） | canvasAspect=2/3, format=.inch4x6 | strategy = .directScale |
| COS-002 | Canvas 橫向 + 6×4（同 3:2） | canvasAspect=3/2, format=.inch6x4 | strategy = .directScale |

### 2.2 Letterboxing

| Test ID | 測試名稱 | 輸入 | 預期結果 |
|---------|----------|------|----------|
| COS-010 | Canvas 豎向 + 5×7（不同比例） | canvasAspect=2/3, format=.inch5x7 | strategy = .letterboxing |
| COS-011 | Letterboxing insets 正確 | 同上 | insets 非零，Canvas 置中 |

### 2.3 Crop

| Test ID | 測試名稱 | 輸入 | 預期結果 |
|---------|----------|------|----------|
| COS-020 | Canvas 豎向 + 8×10（不同比例） | canvasAspect=2/3, format=.inch8x10 | strategy = .crop |
| COS-021 | Crop 保留中心 | 同上 | cropRect 以中心為基準 |

---

## 3. OutputFormat 測試

### 3.1 aspectRatio

| Test ID | 測試名稱 | 輸入 | 預期結果 |
|---------|----------|------|----------|
| OF-001 | 4×6 aspect | .inch4x6 | 2/3 ≈ 0.667 |
| OF-002 | 6×4 aspect | .inch6x4 | 3/2 = 1.5 |
| OF-003 | 5×7 aspect | .inch5x7 | 5/7 ≈ 0.714 |
| OF-004 | 8×10 aspect | .inch8x10 | 4/5 = 0.8 |

### 3.2 dimensionsInch

| Test ID | 測試名稱 | 輸入 | 預期結果 |
|---------|----------|------|----------|
| OF-010 | 4×6 尺寸 | .inch4x6 | (4, 6) |
| OF-011 | 5×7 尺寸 | .inch5x7 | (5, 7) |

---

## 4. CanvasOrientation / PhotoOrientation 測試

| Test ID | 測試名稱 | 輸入 | 預期結果 |
|---------|----------|------|----------|
| CO-001 | 橫向 aspect | .horizontal | 1.5 |
| CO-002 | 豎向 aspect | .vertical | 2/3 |
| PO-001 | 橫向 aspect | .horizontal | 1.5 |
| PO-002 | 豎向 aspect | .vertical | 2/3 |

---

## 5. Swift 測試程式碼範例

```swift
import XCTest
@testable import PhotoStoryCanvasOutput

final class GetGridDimensionsUseCaseTests: XCTestCase {
    
    var sut: GetGridDimensionsUseCase!
    
    override func setUp() {
        super.setUp()
        sut = GetGridDimensionsUseCase()
    }
    
    override func tearDown() {
        sut = nil
        super.tearDown()
    }
    
    func test_verticalCanvas_horizontalPhoto_returnsCorrectDimensions() {
        // Given
        let canvas = CanvasOrientation.vertical
        let photo = PhotoOrientation.horizontal
        
        // When
        let output = sut.execute(canvasOrientation: canvas, photoOrientation: photo)
        
        // Then
        XCTAssertEqual(output.dimensions.totalCols, 6)
        XCTAssertEqual(output.dimensions.totalRows, 6)
        XCTAssertEqual(output.dimensions.photoCols, 6)
        XCTAssertEqual(output.dimensions.photoRows, 4)
    }
    
    func test_horizontalCanvas_verticalPhoto_returnsCorrectDimensions() {
        // Given
        let canvas = CanvasOrientation.horizontal
        let photo = PhotoOrientation.vertical
        
        // When
        let output = sut.execute(canvasOrientation: canvas, photoOrientation: photo)
        
        // Then
        XCTAssertEqual(output.dimensions.totalCols, 6)
        XCTAssertEqual(output.dimensions.totalRows, 6)
        XCTAssertEqual(output.dimensions.photoCols, 4)
        XCTAssertEqual(output.dimensions.photoRows, 6)
    }
}

final class ComputeOutputStrategyUseCaseTests: XCTestCase {
    
    var sut: ComputeOutputStrategyUseCase!
    
    override func setUp() {
        super.setUp()
        sut = ComputeOutputStrategyUseCase()
    }
    
    func test_sameAspect_returnsDirectScale() {
        // Given: Canvas 豎向 (2:3) + 4×6 (2:3)
        let canvasAspect = 2.0 / 3.0
        let format = OutputFormat.inch4x6
        
        // When
        let output = sut.execute(canvasAspect: canvasAspect, outputFormat: format)
        
        // Then
        if case .directScale = output.strategy {
            // Pass
        } else {
            XCTFail("Expected directScale")
        }
    }
    
    func test_differentAspect_returnsLetterboxingOrCrop() {
        // Given: Canvas 豎向 (2:3) + 5×7 (5:7)
        let canvasAspect = 2.0 / 3.0
        let format = OutputFormat.inch5x7
        
        // When
        let output = sut.execute(canvasAspect: canvasAspect, outputFormat: format)
        
        // Then
        switch output.strategy {
        case .directScale:
            XCTFail("Should not be directScale when aspects differ")
        case .letterboxing, .crop:
            break
        }
    }
}
```

---

*章節結束*