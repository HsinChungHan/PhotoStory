# Value Object 定義

## 1. CanvasConfig

### Swift 定義

```swift
public struct CanvasConfig: Equatable {
    public var canvasOrientation: CanvasOrientation
    public var photoOrientation: PhotoOrientation
    
    public init(
        canvasOrientation: CanvasOrientation,
        photoOrientation: PhotoOrientation
    ) {
        self.canvasOrientation = canvasOrientation
        self.photoOrientation = photoOrientation
    }
}
```

### 屬性說明

| 屬性 | 類型 | 說明 |
|------|------|------|
| `canvasOrientation` | `CanvasOrientation` | Canvas 方向（橫/豎） |
| `photoOrientation` | `PhotoOrientation` | 照片方向（橫/豎） |

---

## 2. CanvasOrientation

### Swift 定義

```swift
public enum CanvasOrientation: String, CaseIterable, Equatable {
    case horizontal  // 3:2
    case vertical    // 2:3
    
    public var aspectRatio: CGFloat {
        switch self {
        case .horizontal: return 3.0 / 2.0
        case .vertical: return 2.0 / 3.0
        }
    }
}
```

### 對照表

| Case | 比例 | aspectRatio |
|------|------|-------------|
| `.horizontal` | 3:2 | 1.5 |
| `.vertical` | 2:3 | 0.667 |

---

## 3. PhotoOrientation

### Swift 定義

```swift
public enum PhotoOrientation: String, CaseIterable, Equatable {
    case horizontal  // 3:2
    case vertical    // 2:3
    
    public var aspectRatio: CGFloat {
        switch self {
        case .horizontal: return 3.0 / 2.0
        case .vertical: return 2.0 / 3.0
        }
    }
}
```

---

## 4. OutputFormat

### Swift 定義

```swift
public enum OutputFormat: String, CaseIterable, Equatable {
    case inch2x3
    case inch4x6
    case inch6x4
    case inch3x5
    case inch4_5x6
    case inch6x8
    case inch5x7
    case inch8x10
    case inch10x12
    case inch12x18
    
    public var aspectRatio: CGFloat {
        switch self {
        case .inch2x3, .inch4x6, .inch12x18: return 2.0 / 3.0
        case .inch6x4: return 3.0 / 2.0
        case .inch3x5: return 3.0 / 5.0
        case .inch4_5x6, .inch6x8: return 3.0 / 4.0
        case .inch5x7: return 5.0 / 7.0
        case .inch8x10: return 4.0 / 5.0
        case .inch10x12: return 5.0 / 6.0
        }
    }
    
    public var dimensionsInch: (width: CGFloat, height: CGFloat) {
        // 依 PRD 附錄 B 實作
    }
}
```

### 對照表（PRD 附錄 B）

| Case | 尺寸 (inch) | aspect |
|------|-------------|--------|
| `.inch2x3`, `.inch4x6`, `.inch12x18` | 2×3, 4×6, 12×18 | 2/3 |
| `.inch6x4` | 6×4 | 3/2 |
| `.inch3x5` | 3×5 | 3/5 |
| `.inch4_5x6`, `.inch6x8` | 4.5×6, 6×8 | 3/4 |
| `.inch5x7` | 5×7 | 5/7 |
| `.inch8x10` | 8×10 | 4/5 |
| `.inch10x12` | 10×12 | 5/6 |

---

## 5. CanvasGridDimensions

### Swift 定義

```swift
public struct CanvasGridDimensions: Equatable {
    public let totalCols: Int
    public let totalRows: Int
    public let photoCols: Int
    public let photoRows: Int
    
    public init(totalCols: Int, totalRows: Int, photoCols: Int, photoRows: Int) {
        self.totalCols = totalCols
        self.totalRows = totalRows
        self.photoCols = photoCols
        self.photoRows = photoRows
    }
    
    public static func dimensions(
        canvasOrientation: CanvasOrientation,
        photoOrientation: PhotoOrientation
    ) -> CanvasGridDimensions {
        // 依 PRD 5.2 對照表查表
    }
}
```

### 對照表（PRD 5.2）

| Canvas 方向 | 照片方向 | totalCols | totalRows | photoCols | photoRows |
|-------------|----------|-----------|-----------|-----------|-----------|
| 豎向 (2:3) | 橫向 (3:2) | 6 | 6 | 6 | 4 |
| 豎向 (2:3) | 豎向 (2:3) | 6 | 8 | 6 | 6 |
| 橫向 (3:2) | 橫向 (3:2) | 6 | 4 | 6 | 4 |
| 橫向 (3:2) | 豎向 (2:3) | 6 | 6 | 4 | 6 |

---

## 6. OutputStrategy

### Swift 定義

```swift
public enum OutputStrategy: Equatable {
    case directScale
    case letterboxing(insets: EdgeInsets)
    case crop(cropRect: CGRect)
}
```

### 說明

| Case | 說明 |
|------|------|
| `.directScale` | 輸出 aspect = Canvas aspect，直接等比縮放 |
| `.letterboxing` | Canvas 等比縮小置中，多餘區域填白 |
| `.crop` | 裁切 Canvas 以填滿輸出框，保留中心區域 |

---

*章節結束*