# Canvas 與照片方向選擇流程

## 1. 流程概述

| 項目 | 值 |
|------|-----|
| 流程名稱 | Canvas 與照片方向選擇 |
| 觸發方式 | 建立專案或 Canvas 設定時 |
| 主要目的 | 決定 Canvas 與照片的橫豎方向，並更新 Grid 維度 |

---

## 2. 序列圖（Clean + TCA：View → Feature → UseCase）

```mermaid
sequenceDiagram
    actor User
    
    box rgb(240,248,255) View Layer
        participant Picker as CanvasOrientationPicker
        participant PhotoPicker as PhotoOrientationPicker
    end
    
    box rgb(245,245,245) Domain Layer
        participant Feature as CanvasOutputFeature
        participant UseCase as GetGridDimensionsUseCase
    end
    
    Note over User, UseCase: 選擇 Canvas 方向
    
    User->>Picker: 選擇橫向 / 豎向
    Picker->>Feature: .selectCanvasOrientation(.horizontal)
    Feature->>Feature: 更新 state.canvasConfig.canvasOrientation
    Feature->>UseCase: execute(canvasOrientation, photoOrientation)
    UseCase->>UseCase: 查表 PRD 5.2
    UseCase-->>Feature: GetGridDimensionsOutput(dimensions)
    Feature->>Feature: 更新 state.gridDimensions
    Feature-->>Picker: State 更新
    
    Note over User, UseCase: 選擇照片方向
    
    User->>PhotoPicker: 選擇橫向 / 豎向
    PhotoPicker->>Feature: .selectPhotoOrientation(.vertical)
    Feature->>Feature: 更新 state.canvasConfig.photoOrientation
    Feature->>UseCase: execute(canvasOrientation, photoOrientation)
    UseCase->>UseCase: 查表 PRD 5.2
    UseCase-->>Feature: GetGridDimensionsOutput(dimensions)
    Feature->>Feature: 更新 state.gridDimensions
    Feature-->>PhotoPicker: State 更新
```

---

## 3. 分階段說明

### 階段 1：選擇 Canvas 方向

| 步驟 | 動作 | 說明 |
|------|------|------|
| 1 | 用戶選擇橫向或豎向 | 觸發 UI |
| 2 | View 發送 `.selectCanvasOrientation` | Feature 更新 canvasConfig |
| 3 | Feature 呼叫 GetGridDimensionsUseCase | 依新 config 查表 |
| 4 | 更新 gridDimensions | 供 WidgetGrid 使用 |

### 階段 2：選擇照片方向

| 步驟 | 動作 | 說明 |
|------|------|------|
| 1 | 用戶選擇橫向或豎向 | 觸發 UI |
| 2 | View 發送 `.selectPhotoOrientation` | Feature 更新 canvasConfig |
| 3 | Feature 呼叫 GetGridDimensionsUseCase | 依新 config 查表 |
| 4 | 更新 gridDimensions | 供 WidgetGrid 使用 |

---

## 4. Grid 維度對照（PRD 5.2）

| Canvas 方向 | 照片方向 | totalCols | totalRows | photoCols | photoRows |
|-------------|----------|-----------|-----------|-----------|-----------|
| 豎向 (2:3) | 橫向 (3:2) | 6 | 6 | 6 | 4 |
| 豎向 (2:3) | 豎向 (2:3) | 6 | 8 | 6 | 6 |
| 橫向 (3:2) | 橫向 (3:2) | 6 | 4 | 6 | 4 |
| 橫向 (3:2) | 豎向 (2:3) | 6 | 6 | 4 | 6 |

---

*章節結束*