# Package 完整概述

## 1. Package 基本資訊

| 項目 | 值 |
|------|-----|
| Package 名稱 | `PhotoStoryWidgetGrid` |
| 類型 | Swift Package (Library) |
| 框架 | SwiftUI |
| 最低版本 | iOS 15.0 / macOS 12.0 |
| 依賴 | 無外部依賴 |

---

## 2. 功能範圍

### 2.1 包含的功能（In Scope）

| 功能 | 說明 |
|------|------|
| **網格渲染** | 渲染 4×2 網格系統 |
| **Widget 放置** | 支援 S/M/L/XL 四種尺寸的 Widget 放置 |
| **拖放互動** | 長按拖動 Widget 到指定網格位置 |
| **佈局計算** | 自動計算 Widget 位置、檢測碰撞 |
| **優先級管理** | 空間不足時按優先級決定溢出 |
| **內容溢出處理** | Widget 內容換行/截斷處理 |
| **隱藏/顯示** | Widget 隱藏時釋放空間 |
| **空間狀態** | 顯示已使用/剩餘格子數 |

### 2.2 不包含的功能（Out of Scope）

| 功能 | 說明 | 由誰負責 |
|------|------|----------|
| Widget 內容編輯 | 編輯 Widget 的具體內容（文字、顏色） | 主 App |
| 資料持久化 | 儲存/讀取 Widget 配置 | 主 App |
| 網路請求 | 取得 EXIF、天氣等資料 | 主 App |
| 照片處理 | 照片裁切、濾鏡 | 主 App |
| 匯出功能 | 輸出最終圖片 | 主 App |

---

## 3. 使用者互動總覽

### 3.1 主要互動流程

```
┌─────────────────────────────────────────────────────────────┐
│                                                             │
│  1. 添加 Widget                                             │
│     用戶點擊 [+添加] → 選擇 Widget 類型 → Widget 添加到列表 │
│     ↓                                                       │
│  2. 拖放定位                                                │
│     長按 Widget → 拖動到 Canvas Grid → 放置到目標位置       │
│     ↓                                                       │
│  3. 調整尺寸                                                │
│     點擊 Widget → 選擇 S/M/L/XL 尺寸 → 自動重新佈局        │
│     ↓                                                       │
│  4. 隱藏/刪除                                               │
│     點擊 👁️ 隱藏 / 點擊 🗑️ 刪除 → 釋放格子空間             │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### 3.2 系統行為總覽

| 行為 | 觸發條件 | 系統反應 |
|------|----------|----------|
| 顯示網格線 | 長按 Widget 開始拖動 | Canvas 顯示 4×2 網格虛線 |
| 有效位置預覽 | 拖動到空白格子 | 顯示綠色邊框 + 半透明預覽 |
| 無效位置提示 | 拖動到已佔用格子 | 顯示紅色邊框 + 🚫 |
| 放置成功 | 放開手指於有效位置 | Widget 放置，網格線消失 |
| 彈回原位 | 放開手指於無效位置 | Widget 動畫彈回 |
| 空間不足提示 | 添加 Widget 時空間不夠 | 顯示警告彈窗 |
| 內容截斷 | Widget 內容超出邊界 | 自動換行 → 截斷 + ... |

---

## 4. 核心設計決策

| 決策項目 | 選擇 | 原因 |
|----------|------|------|
| 網格大小 | 4×2 (8格) | 符合 Widget 區域兩行高的限制 |
| 優先級生效時機 | 僅空間不足時 | 給用戶更多佈局控制權 |
| 內容溢出處理 | 換行 → 截斷 | 不縮小字體，保持可讀性 |
| 拖放衝突 | 禁止放置 | 簡單直觀，避免複雜交換邏輯 |
| 隱藏 Widget | 不佔空間 | 釋放格子給其他 Widget 使用 |
| 字體大小 | 固定 12pt | 統一視覺，不根據內容縮放 |

---

## 5. 技術約束

| 約束 | 說明 |
|------|------|
| SwiftUI Only | 不使用 UIKit（除非必要的橋接） |
| 無外部依賴 | 不依賴第三方 Library |
| 純 UI Package | 不包含網路、資料庫等 Infrastructure |
| iOS 15+ | 使用 SwiftUI 3.0 特性（如 `AsyncImage`、改進的手勢） |

---

## 6. Package 公開 API 概覽

### 6.1 主要 View

```swift
// 主入口 - Widget 網格視圖
public struct WidgetGridView: View

// 單個 Widget 單元
public struct WidgetCell: View

// 網格覆蓋層（拖放時顯示）
public struct GridOverlay: View
```

### 6.2 Domain Model

```swift
// Widget 資料模型
public struct Widget: Identifiable, Equatable

// Widget 尺寸
public enum WidgetSize: String, CaseIterable

// Widget 類型
public enum WidgetType: String, CaseIterable

// 網格位置
public struct GridPosition: Equatable
```

### 6.3 Domain Layer（Feature + UseCase）

本 Package 依 **Clean Architecture + TCA** 設計，Domain 層僅使用 **Feature（TCA Reducer）** 與 **UseCase**，不使用 Manager / ViewModel。

| 模組 | 類型 | 說明 |
|------|------|------|
| **WidgetGridFeature** | Feature (TCA Reducer) | 持有 State、接收 Action、呼叫 UseCase、更新 State |
| **PlaceWidgetUseCase** | UseCase | 放置 Widget、碰撞檢測、更新佈局 |
| **RemoveWidgetUseCase** | UseCase | 移除 Widget、釋放格子 |
| **CanPlaceWidgetUseCase** | UseCase | 檢查指定位置是否可放置 |
| **LayoutWidgetsUseCase** | UseCase | 依優先級重排、空間不足時溢出 |
| **StartDragUseCase** / **EndDragUseCase** | UseCase（可選） | 拖動開始/結束的狀態與吸附邏輯，或由 Feature Reducer 內處理 |

可選：**WidgetLayoutRepositoryProtocol** + **InMemoryWidgetLayoutRepository**（若需資料來源抽象，供未來持久化）。

---

## 7. 與主 App 的整合方式

```swift
// 在主 App 中使用（TCA Store 驅動）
import PhotoStoryWidgetGrid
import ComposableArchitecture

struct ContentView: View {
    let store: StoreOf<WidgetGridFeature>
    
    var body: some View {
        WidgetGridView(store: store)
    }
}

// 或：主 App 建立 Store，傳入 onWidgetTap / onLayoutChange 等 Effect
let store = Store(initialState: WidgetGridFeature.State(widgets: [])) {
    WidgetGridFeature(onWidgetTap: { ... }, onLayoutChange: { ... })
}
```

---

*章節結束*
