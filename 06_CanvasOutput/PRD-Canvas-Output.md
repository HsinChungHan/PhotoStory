# PhotoStory Canvas 輸出系統 PRD

## 文件概述

| 項目 | 說明 |
|------|------|
| 文件類型 | 產品需求規格 |
| 版本 | v1.0 |
| 最後更新 | 2026-02-05 |
| 相關文件 | [Widget 網格系統](../03_WidgetGrid/PRD-Widget-Grid-System.md)、[Widget 規格](../05_WidgetSpecs/README.md) |

---

## 1. 設計目標

建立 Canvas 輸出系統，使使用者能：
1. 選擇 Canvas 與照片的橫豎方向
2. 在 Canvas 上編輯（照片 + Widgets）
3. 輸出為指定尺寸的圖片，且**所見即所得**（預覽與輸出比例一致）

**核心原則**：以照片為主設計 Grid 結構，確保照片比例不變形，且輸出時絕不 stretch。

---

## 2. 使用者流程

```
1. 選擇 Canvas 方向（橫 / 豎）
2. 選擇照片方向（橫 / 豎）
3. 編輯 Canvas（選擇照片、新增/編輯 Widgets）
4. 選擇輸出尺寸
5. 輸出圖片
```

---

## 3. Canvas 與照片方向

### 3.1 Canvas 方向

| 選項 | 比例 | 說明 |
|------|------|------|
| 橫向 | 3:2 | 寬 > 高 |
| 豎向 | 2:3 | 高 > 寬 |

### 3.2 照片方向

| 選項 | 比例 | 說明 |
|------|------|------|
| 橫向 | 3:2 | 橫式照片 |
| 豎向 | 2:3 | 直式照片 |

---

## 4. 輸出尺寸表

| 尺寸 (inch) | 比例 | 寬/高 (aspect) | 建議 Canvas 方向 |
|-------------|------|----------------|------------------|
| 2×3, 4×6, 12×18 | 2:3 | 0.67 | 豎向 |
| 6×4 | 3:2 | 1.50 | 橫向 |
| 3×5 | 3:5 | 0.60 | 豎向 |
| 4.5×6, 6×8 | 3:4 | 0.75 | 豎向 |
| 5×7 | 5:7 | 0.71 | 豎向 |
| 8×10 | 4:5 | 0.80 | 豎向 |
| 10×12 | 5:6 | 0.83 | 豎向 |

---

## 5. Grid 結構（方案 B：以照片為主）

### 5.1 佈局原則

- **照片區**：嚴格維持 3:2 或 2:3 比例
- **Widget 區**：固定 2 rows × 6 cols
- **Grid**：統一 cell 尺寸，照片與 Widget 共用

### 5.2 Grid 維度對照表

| Canvas 方向 | 照片方向 | totalCols | totalRows | photoCols | photoRows | 佈局 |
|-------------|----------|-----------|-----------|-----------|-----------|------|
| 豎向 (2:3) | 橫向 (3:2) | 6 | 6 | 6 | 4 | 照片上、Widget 下 |
| 豎向 (2:3) | 豎向 (2:3) | 6 | 8 | 6 | 6 | 照片上、Widget 下 |
| 橫向 (3:2) | 橫向 (3:2) | 6 | 4 | 6 | 4 | 照片=全 Canvas，無 Widget 區* |
| 橫向 (3:2) | 豎向 (2:3) | 6 | 6 | 4 | 6 | 照片左、Widget 右 |

\* 橫向 Canvas + 橫向照片時，若需 Widget 區，可採用 9×6 等擴展 grid，依實作決定。

### 5.3 單格尺寸計算

```
// 1. 取得 Canvas 實際顯示尺寸（依 outputAspect 約束）
canvasAspect = canvasOrientation == .vertical ? 2/3 : 3/2

// 2. 在螢幕上，Canvas 以 aspectRatio 約束
CanvasView.aspectRatio(canvasAspect, contentMode: .fit)

// 3. 從 GeometryReader 取得實際寬高
canvasWidth = geo.size.width
canvasHeight = geo.size.height

// 4. 單格尺寸
cellWidth  = canvasWidth / totalCols
cellHeight = canvasHeight / totalRows
```

### 5.4 cellAspect 推導

由「照片區比例正確」反推：

```
photoRegionAspect = (photoCols × cellW) / (photoRows × cellH) = photoAspect

cellAspect = cellW / cellH = photoAspect × photoRows / photoCols
```

---

## 6. 預覽與輸出一致性

### 6.1 預覽顯示

- Canvas 容器使用 `.aspectRatio(canvasAspect, contentMode: .fit)`
- 預覽比例 = Canvas 方向決定的比例（2:3 或 3:2）
- 使用者所見的 Canvas 比例與編輯時一致

### 6.2 輸出時機

- 使用者選擇輸出格式（如 4×6、5×7）
- 輸出格式的 aspect 可能與 Canvas aspect 不同

### 6.3 輸出策略（絕不 stretch）

| 情況 | 處理方式 |
|------|----------|
| 輸出 aspect = Canvas aspect | 直接等比縮放輸出 |
| 輸出 aspect ≠ Canvas aspect | **Letterboxing** 或 **Crop**，絕不 stretch |

**Letterboxing**：Canvas 等比縮小置中，多餘區域填白（或指定背景色）

**Crop**：裁切 Canvas 以填滿輸出框，保留中心區域

### 6.4 輸出解析度

```
// 以 4×6 inch、300 DPI 為例
outputWidthPx  = 4 * 300 = 1200
outputHeightPx = 6 * 300 = 1800

// 單格像素（與預覽相同的 grid 維度）
cellW_px = outputWidthPx / totalCols
cellH_px = outputHeightPx / totalRows
```

---

## 7. 資料結構

### 7.1 Canvas 設定

```swift
struct CanvasConfig {
    var canvasOrientation: CanvasOrientation  // .horizontal(3:2) | .vertical(2:3)
    var photoOrientation: PhotoOrientation  // .horizontal(3:2) | .vertical(2:3)
}

enum CanvasOrientation {
    case horizontal  // 3:2
    case vertical    // 2:3
    var aspectRatio: CGFloat { ... }
}

enum PhotoOrientation {
    case horizontal  // 3:2
    case vertical    // 2:3
    var aspectRatio: CGFloat { ... }
}
```

### 7.2 輸出格式

```swift
enum OutputFormat: String, CaseIterable {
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
    
    var aspectRatio: CGFloat { ... }
    var dimensionsInch: (width: CGFloat, height: CGFloat) { ... }
}
```

### 7.3 Grid 維度查表

```swift
struct CanvasGridDimensions {
    let totalCols: Int
    let totalRows: Int
    let photoCols: Int
    let photoRows: Int
    
    static func dimensions(
        canvasOrientation: CanvasOrientation,
        photoOrientation: PhotoOrientation
    ) -> CanvasGridDimensions
}
```

---

## 8. UI 規格

### 8.1 Canvas 方向選擇

- 位置：建立新專案或 Canvas 設定時
- 選項：橫向、豎向
- 可搭配示意圖

### 8.2 照片方向選擇

- 位置：選擇照片後或 Canvas 設定時
- 選項：橫向 (3:2)、豎向 (2:3)

### 8.3 輸出尺寸選擇

- 位置：輸出/匯出流程
- 顯示：尺寸列表（4×6、5×7、8×10...）及比例
- 當選擇的格式與 Canvas 比例不同時：顯示預覽（letterboxing 或 crop 效果）並讓使用者確認

### 8.4 預覽提示

- 在 Canvas 編輯區旁可顯示「輸出比例：將依 Canvas 方向輸出」
- 輸出前顯示最終預覽，標示裁切或留白區域

---

## 9. 實作檢查清單

### Phase 1：Canvas 設定
- [ ] Canvas 方向選擇 UI
- [ ] 照片方向選擇 UI
- [ ] CanvasConfig 資料結構
- [ ] 依 (canvas, photo) 決定 grid 維度

### Phase 2：Grid 整合
- [ ] LayoutState 支援動態 rows/cols（或新增 CanvasLayoutState）
- [ ] 單格尺寸計算依 canvasAspect
- [ ] Canvas 容器 aspectRatio 約束
- [ ] 照片區、Widget 區依 grid 正確定位

### Phase 3：輸出
- [ ] 輸出格式列舉與對照表
- [ ] 等比縮放輸出 pipeline
- [ ] Letterboxing / Crop 處理（當 aspect 不符時）
- [ ] 輸出前預覽

### Phase 4：驗證
- [ ] 照片比例不變形（各組合）
- [ ] 預覽與輸出比例一致（aspect 相符時）
- [ ] 元件相對位置不變

---

## 10. 邊界情況

| 情況 | 處理 |
|------|------|
| 橫向 Canvas + 橫向照片，需 Widget 區 | 採用擴展 grid（如 9×6）或限制此組合 |
| 輸出格式 aspect 與 Canvas 差異過大 | 建議 Letterboxing，避免過度裁切 |
| 使用者變更 Canvas 方向 | 需確認是否清空或轉換現有佈局 |

---

## 11. 相關模組

| 模組 | 職責 |
|------|------|
| PhotoStoryWidgetGrid | Grid 渲染、LayoutState、Widget 定位 |
| PhotoStoryWidgetEditor | Widget 編輯、照片選擇 |
| 新增：CanvasOutput | 輸出格式、輸出 pipeline、Letterboxing/Crop |

---

## 附錄 A：Grid 維度計算公式

### 堆疊佈局（照片上、Widget 下）

```
totalCols = 6
totalRows = photoRows + 2

約束：(photoRows+2) / photoRows = photoAspect / outputAspect
→ photoRows = 2 × outputAspect / (photoAspect - outputAspect)

適用條件：photoAspect > outputAspect
```

### 並排佈局（照片左、Widget 右）

```
totalRows = 6
totalCols = photoCols + 6

約束：(photoCols+6) / photoCols = outputAspect / photoAspect
→ photoCols = 6 × photoAspect / (outputAspect - photoAspect)

適用條件：outputAspect > photoAspect
```

---

## 附錄 B：輸出格式 aspect 對照

```swift
// 寬×高 (inch)，aspect = width/height
case .inch2x3, .inch4x6, .inch12x18: return 2/3   // 0.67
case .inch6x4: return 3/2   // 1.50
case .inch3x5: return 3/5   // 0.60
case .inch4_5x6, .inch6x8: return 3/4   // 0.75
case .inch5x7: return 5/7   // 0.71
case .inch8x10: return 4/5  // 0.80
case .inch10x12: return 5/6 // 0.83
```

---

*章節結束*
