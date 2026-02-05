# Domain Model 職責

## 1. CanvasConfig（Value Object）

### 概述

`CanvasConfig` 描述 Canvas 與照片的方向設定，為純資料結構。

| 屬性 | 類型 | 說明 |
|------|------|------|
| `canvasOrientation` | `CanvasOrientation` | Canvas 方向（橫/豎） |
| `photoOrientation` | `PhotoOrientation` | 照片方向（橫/豎） |

---

## 2. CanvasOrientation（Value Object / Enum）

### 概述

| 選項 | 比例 | aspectRatio |
|------|------|-------------|
| `.horizontal` | 3:2 | 1.5 |
| `.vertical` | 2:3 | 0.667 |

---

## 3. PhotoOrientation（Value Object / Enum）

### 概述

| 選項 | 比例 | aspectRatio |
|------|------|-------------|
| `.horizontal` | 3:2 | 1.5 |
| `.vertical` | 2:3 | 0.667 |

---

## 4. OutputFormat（Value Object / Enum）

### 概述

| Case | 尺寸 (inch) | aspectRatio |
|------|-------------|-------------|
| `.inch2x3`, `.inch4x6`, `.inch12x18` | 2×3, 4×6, 12×18 | 2/3 |
| `.inch6x4` | 6×4 | 3/2 |
| `.inch3x5` | 3×5 | 3/5 |
| `.inch4_5x6`, `.inch6x8` | 4.5×6, 6×8 | 3/4 |
| `.inch5x7` | 5×7 | 5/7 |
| `.inch8x10` | 8×10 | 4/5 |
| `.inch10x12` | 10×12 | 5/6 |

---

## 5. CanvasGridDimensions（Value Object）

### 概述

| 屬性 | 類型 | 說明 |
|------|------|------|
| `totalCols` | `Int` | 總欄數 |
| `totalRows` | `Int` | 總行數 |
| `photoCols` | `Int` | 照片區欄數 |
| `photoRows` | `Int` | 照片區行數 |

---

## 6. OutputStrategy（Value Object / Enum）

### 概述

| Case | 說明 |
|------|------|
| `.directScale` | 輸出 aspect = Canvas aspect，直接等比縮放 |
| `.letterboxing` | Canvas 等比縮小置中，多餘區域填白 |
| `.crop` | 裁切 Canvas 以填滿輸出框，保留中心區域 |

---

*章節結束*