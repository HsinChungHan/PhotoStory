# Package 完整概述

## 1. Package 基本資訊

| 項目 | 值 |
|------|-----|
| Package 名稱 | `PhotoStoryCanvasOutput` |
| 類型 | Swift Package (Library) |
| 框架 | SwiftUI |
| 最低版本 | iOS 15.0 / macOS 12.0 |
| 依賴 | PhotoStoryWidgetGrid、PhotoStoryWidgetEditor（或主 App 整合） |

---

## 2. 功能範圍

### 2.1 包含的功能（In Scope）

| 功能 | 說明 |
|------|------|
| **Canvas 方向選擇** | 橫向 (3:2)、豎向 (2:3) |
| **照片方向選擇** | 橫向 (3:2)、豎向 (2:3) |
| **Grid 維度查表** | 依 (canvas, photo) 決定 totalCols、totalRows、photoCols、photoRows |
| **輸出格式列舉** | 2×3、4×6、5×7、8×10 等沖印尺寸 |
| **輸出 pipeline** | 等比縮放、Letterboxing、Crop（絕不 stretch） |
| **輸出前預覽** | 顯示 letterboxing 或 crop 效果 |

### 2.2 不包含的功能（Out of Scope）

| 功能 | 說明 | 由誰負責 |
|------|------|----------|
| 網格渲染 | 照片區、Widget 區的實際渲染 | PhotoStoryWidgetGrid |
| Widget 編輯 | 編輯 Widget 內容 | PhotoStoryWidgetEditor |
| 照片選擇 | 選擇/裁切照片 | 主 App |
| 圖片實際繪製 | 將 Canvas 轉為 UIImage/NSImage | 主 App 或本 Package 的 OutputRenderer |

---

## 3. 使用者互動總覽

### 3.1 主要互動流程

```
┌─────────────────────────────────────────────────────────────┐
│                                                             │
│  1. 選擇 Canvas 方向                                        │
│     建立專案或設定時 → 橫向 / 豎向                          │
│     ↓                                                       │
│  2. 選擇照片方向                                            │
│     選擇照片後 → 橫向 (3:2) / 豎向 (2:3)                   │
│     ↓                                                       │
│  3. 編輯 Canvas                                             │
│     選擇照片、新增/編輯 Widgets（由 WidgetGrid + Editor）   │
│     ↓                                                       │
│  4. 選擇輸出尺寸                                            │
│     輸出流程 → 4×6、5×7、8×10...                           │
│     ↓                                                       │
│  5. 輸出圖片                                                │
│     等比縮放 / Letterboxing / Crop → 輸出檔案               │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### 3.2 系統行為總覽

| 行為 | 觸發條件 | 系統反應 |
|------|----------|----------|
| 更新 Grid 維度 | 變更 Canvas 或照片方向 | 依對照表更新 totalCols/Rows、photoCols/Rows |
| 預覽比例 | Canvas 顯示 | aspectRatio(canvasAspect, contentMode: .fit) |
| 輸出 aspect 相符 | 選擇與 Canvas 同比例的格式 | 直接等比縮放輸出 |
| 輸出 aspect 不符 | 選擇不同比例的格式 | Letterboxing 或 Crop，絕不 stretch |

---

## 4. 核心設計決策

| 決策項目 | 選擇 | 原因 |
|----------|------|------|
| 佈局方案 | 方案 B（以照片為主） | 照片比例不變形，輸出時絕不 stretch |
| Grid 維度 | 查表法 | PRD 5.2 對照表，四種組合固定 |
| 輸出策略 | Letterboxing / Crop | 絕不 stretch，保持照片比例 |
| 架構 | Clean + TCA | 與 WidgetGrid、WidgetEditor 一致 |

---

## 5. 技術約束

| 約束 | 說明 |
|------|------|
| SwiftUI Only | 不使用 UIKit（除非必要的橋接） |
| 純 UI Package | 輸出 pipeline 可為純計算 + Image 渲染 |
| iOS 15+ | 使用 SwiftUI 3.0 特性 |

---

## 6. Package 公開 API 概覽

### 6.1 主要 View（可選）

```swift
// Canvas 方向選擇（可整合至主 App）
public struct CanvasOrientationPicker: View

// 輸出尺寸選擇
public struct OutputFormatPicker: View

// 輸出前預覽（letterboxing / crop 效果）
public struct OutputPreviewView: View
```

### 6.2 Domain Model

```swift
// Canvas 設定
public struct CanvasConfig: Equatable

// Canvas 方向
public enum CanvasOrientation: String, CaseIterable

// 照片方向
public enum PhotoOrientation: String, CaseIterable

// 輸出格式
public enum OutputFormat: String, CaseIterable

// Grid 維度
public struct CanvasGridDimensions: Equatable
```

### 6.3 Domain Layer（Feature + UseCase）

| 模組 | 類型 | 說明 |
|------|------|------|
| **CanvasOutputFeature** | Feature (TCA Reducer) | 持有 State、接收 Action、呼叫 UseCase、更新 State |
| **GetGridDimensionsUseCase** | UseCase | 依 (canvas, photo) 查表回傳 CanvasGridDimensions |
| **ComputeOutputStrategyUseCase** | UseCase | 依 outputFormat 與 canvasAspect 決定 Letterboxing 或 Crop |
| **RenderOutputUseCase** | UseCase | 將 Canvas 內容渲染為指定尺寸的圖片（可選，或由主 App 實作） |

---

## 7. 與主 App 的整合方式

```swift
// 在主 App 中使用
import PhotoStoryCanvasOutput
import ComposableArchitecture

// 建立 Store
let store = Store(initialState: CanvasOutputFeature.State(
    canvasConfig: CanvasConfig(canvasOrientation: .vertical, photoOrientation: .horizontal),
    selectedOutputFormat: .inch4x6
)) {
    CanvasOutputFeature()
}

// 或整合至既有 Canvas 編輯流程
CanvasOutputView(store: store)
```

---

*章節結束*