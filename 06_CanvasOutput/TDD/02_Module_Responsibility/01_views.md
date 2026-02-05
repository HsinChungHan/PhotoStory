# View 模組職責

## 1. CanvasOrientationPicker（Canvas 方向選擇）

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Views/CanvasOrientationPicker.swift` |
| 類型 | `public struct` |
| 協議 | `View` |
| 可見性 | `public` |

### 職責

| 職責 | 說明 |
|------|------|
| 顯示選項 | 橫向、豎向兩個選項，可搭配示意圖 |
| 觸發 Action | 選擇時發送 `.selectCanvasOrientation(CanvasOrientation)` |
| 狀態綁定 | 訂閱 Store，顯示當前選中狀態 |

### 禁止事項

| 禁止 | 原因 |
|------|------|
| ❌ 包含 Grid 維度計算 | 應由 UseCase 處理 |
| ❌ 直接修改 State | 應透過發送 Feature Action |

### 公開 API

```swift
public struct CanvasOrientationPicker: View {
    public init(store: StoreOf<CanvasOutputFeature>)
}
```

---

## 2. OutputFormatPicker（輸出尺寸選擇）

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Views/OutputFormatPicker.swift` |
| 類型 | `public struct` |
| 協議 | `View` |
| 可見性 | `public` |

### 職責

| 職責 | 說明 |
|------|------|
| 顯示尺寸列表 | 4×6、5×7、8×10 等及比例 |
| 觸發 Action | 選擇時發送 `.selectOutputFormat(OutputFormat)` |
| 狀態綁定 | 訂閱 Store，顯示當前選中格式 |

### 禁止事項

| 禁止 | 原因 |
|------|------|
| ❌ 判斷 letterboxing/crop | 應由 UseCase 處理 |
| ❌ 直接修改 State | 應透過發送 Feature Action |

### 公開 API

```swift
public struct OutputFormatPicker: View {
    public init(store: StoreOf<CanvasOutputFeature>)
}
```

---

## 3. OutputPreviewView（輸出前預覽）

### 基本資訊

| 項目 | 值 |
|------|-----|
| 檔案 | `Views/OutputPreviewView.swift` |
| 類型 | `public struct` |
| 協議 | `View` |
| 可見性 | `public` |

### 職責

| 職責 | 說明 |
|------|------|
| 顯示預覽 | 依 outputStrategy 顯示 letterboxing 或 crop 效果 |
| 標示區域 | 裁切或留白區域視覺標示 |
| 狀態綁定 | 訂閱 Store 的 gridDimensions、outputStrategy |

### 禁止事項

| 禁止 | 原因 |
|------|------|
| ❌ 計算輸出策略 | 應由 ComputeOutputStrategyUseCase 處理 |
| ❌ 直接修改 State | 應透過發送 Feature Action |

### 公開 API

```swift
public struct OutputPreviewView: View {
    public init(store: StoreOf<CanvasOutputFeature>)
}
```

---

## 4. View 之間的關係圖

```
┌─────────────────────────────────────────────────────────────┐
│                    主 App / Canvas 編輯流程                  │
│                                                             │
│  ┌─────────────────────┐  ┌─────────────────────┐         │
│  │ CanvasOrientation    │  │ PhotoOrientation    │         │
│  │ Picker               │  │ Picker（可整合）     │         │
│  └──────────┬───────────┘  └──────────┬───────────┘         │
│             └────────────┬────────────┘                     │
│                          │ 共用 CanvasOutputFeature Store   │
│                          ▼                                  │
│  ┌─────────────────────┐  ┌─────────────────────┐         │
│  │ OutputFormatPicker  │  │ OutputPreviewView    │         │
│  │ （輸出流程）         │  │ （輸出前確認）       │         │
│  └─────────────────────┘  └─────────────────────┘         │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

*章節結束*