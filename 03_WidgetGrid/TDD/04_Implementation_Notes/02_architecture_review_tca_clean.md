# PhotoStoryWidgetGrid 架構檢視：TCA 與 Clean Architecture

## 1. 結論摘要

| 架構 | 是否符合 | 說明 |
|------|----------|------|
| **TCA (The Composable Architecture)** | ❌ **不符合** | 未採用 State / Action / Reducer / Store / Effect，目前為 **MVVM + Manager** 單向資料流 |
| **Clean Architecture** | ⚠️ **部分符合** | 有明確的 Entity（Model）層與依賴方向，但缺少 Use Case 抽象、Repository，且 Manager 混合狀態與業務邏輯 |

---

## 2. TCA 檢視

### 2.1 TCA 核心要素

| 要素 | 說明 | 本專案現況 |
|------|------|------------|
| **State** | 單一、不可變的狀態結構 | 無集中 State；狀態分散在 `GridLayoutManager`、`DragDropManager` 及 View 的 `@State` |
| **Action** | 所有使用者/系統事件的枚舉 | 無 Action 枚舉；事件透過直接呼叫 Manager 方法（如 `place`, `remove`）處理 |
| **Reducer** | `(State, Action) -> (State, Effect)` 純函數 | 無 Reducer；邏輯在 Manager 方法內，且帶有副作用（改寫 `@Published`） |
| **Store** | 持有 State、發送 Action、訂閱變更 | 無 Store；由 `ObservableObject` Manager 取代，View 直接訂閱 Manager |
| **Effect** | 非同步/副作用（API、導航等） | 無 Effect 抽象；非同步與副作用散落在 Manager 與 View |

### 2.2 程式碼對照

**TCA 典型寫法（對比用）：**
```swift
// 本專案沒有以下結構
enum WidgetGridAction {
    case placeWidget(Widget, GridPosition)
    case removeWidget(Widget)
    case dragStarted(Widget)
    case dragEnded(Widget, GridPosition)
}

struct WidgetGridState { ... }

func widgetGridReducer(state: inout WidgetGridState, action: WidgetGridAction) -> Effect<WidgetGridAction> { ... }
```

**本專案實際寫法：**
```swift
// WidgetGridView 直接持有 Manager、呼叫方法
@StateObject private var layoutManager = GridLayoutManager()
@StateObject private var dragManager = DragDropManager()
// ...
layoutManager.place(widget: moved, at: newPos)
layoutManager.remove(widget: widget)
```

### 2.3 TCA 檢視小結

- 未採用 TCA 的 **State / Action / Reducer / Store / Effect** 任一要素。
- 狀態與行為由 **ObservableObject Manager + SwiftUI Binding/回調** 驅動，屬於 **MVVM + Manager**，資料流雖為單向（使用者操作 → Manager → @Published → View），但並非 TCA。

---

## 3. Clean Architecture 檢視

### 3.1 Clean Architecture 四層與依賴規則

```
┌─────────────────────────────────────────────────────────────┐
│  Frameworks & Drivers (UI, DB, API)                        │  ← 最外層
├─────────────────────────────────────────────────────────────┤
│  Interface Adapters (Presenters, ViewModels, Gateways)     │
├─────────────────────────────────────────────────────────────┤
│  Application Business Rules (Use Cases)                    │
├─────────────────────────────────────────────────────────────┤
│  Enterprise Business Rules (Entities)                     │  ← 最內層
└─────────────────────────────────────────────────────────────┘
依賴規則：內層不依賴外層；外層依賴內層（介面）。
```

### 3.2 本專案對應關係

| Clean 層 | 本專案對應 | 符合度 | 說明 |
|----------|------------|--------|------|
| **Entities** | `Models/`（Widget, WidgetSize, WidgetType, GridPosition, LayoutState, WidgetConfig, WidgetStyle） | ✅ 符合 | 純資料、無 UI/框架依賴，可視為 Entity / Value Object |
| **Use Cases** | 無獨立層 | ❌ 缺失 | 無「PlaceWidgetUseCase」「SwapWidgetsUseCase」等介面與實作；邏輯寫在 `GridLayoutManager` 內 |
| **Interface Adapters** | `Managers/`（GridLayoutManager, DragDropManager） | ⚠️ 混合 | 同時扮演 ViewModel（狀態、@Published）與業務邏輯（place、remove、canPlace、performSwap）；無 Presenter/ViewModel 與 Use Case 分離 |
| **Frameworks & Drivers** | `Views/`（WidgetGridView, WidgetCell, …） | ✅ 符合 | SwiftUI View，依賴 Manager 與 Model |

### 3.3 依賴方向

- **Model → 無依賴**：Models 不依賴 View / Manager / SwiftUI ✅  
- **Manager → Model**：GridLayoutManager、DragDropManager 依賴 Widget、GridPosition 等 ✅  
- **View → Manager + Model**：View 依賴具體 Manager 與 Model ⚠️  

依賴方向大體是 **外層 → 內層**，符合 Clean 的依賴規則。但：

- 沒有 **Use Case 介面**（例如 `PlaceWidgetUseCaseProtocol`），無法從外層只依賴抽象。
- 沒有 **Repository / Gateway**：資料僅存在 Manager 的記憶體中，若未來要持久化或接 API，會直接改 Manager，而非透過介面注入。

### 3.4 與 Clean 的差異整理

| 項目 | Clean 期望 | 本專案 |
|------|------------|--------|
| 業務邏輯位置 | Use Case（獨立、可測、無 UI） | 在 GridLayoutManager 內 |
| 狀態與業務分離 | ViewModel 持狀態，委派 Use Case 執行邏輯 | Manager 同時持狀態與執行邏輯 |
| 資料取得 | Repository 介面，Use Case 依賴介面 | 無 Repository；Manager 自己持 `placedWidgets`、`grid` |
| 依賴反轉 | View/ViewModel 依賴 Use Case 介面 | View 依賴具體 Manager |

---

## 4. 本專案實際架構（對照 TDD 文件）

文件定義為 **MVVM + Manager**：

- **View Layer**：WidgetGridView, WidgetCell, GridOverlay, DragPreview, InteractivePreview, WidgetGridCollectionView  
- **Manager Layer**：GridLayoutManager（網格狀態、放置/移除/互換）、DragDropManager（拖動狀態）  
- **Model Layer**：Widget, WidgetSize, WidgetType, GridPosition, LayoutState, WidgetConfig, WidgetStyle  

資料流：**User Action → View 呼叫 Manager → Manager 更新 @Published → View 重繪**，屬單向但非 TCA。

---

## 5. 建議（若要靠近 TCA 或 Clean）

### 5.1 若希望靠近 TCA

- 引入 **State**（例如 `WidgetGridState` 含 grid、placedWidgets、dragState 等）。
- 定義 **Action** 枚舉（place、remove、dragStarted、dragEnded、swap 等）。
- 實作 **Reducer**：`(State, Action) -> (State, Effect)`，將現有 GridLayoutManager 的 place/remove/swap 邏輯遷入。
- 用 **Store**（或 TCA 的 `Store`）持有 State、發送 Action、驅動 View；Manager 可改為 Store 的底層實作或移除。
- 非同步或副作用（若日後有）以 **Effect** 處理。

### 5.2 若希望靠近 Clean Architecture

- **抽出 Use Cases**：  
  - 例如 `PlaceWidgetUseCase`、`RemoveWidgetUseCase`、`SwapWidgetsUseCase`、`CanPlaceWidgetUseCase`。  
  - 介面定義在內層（或 Domain），實作可放在 Application 層，依賴 Entity 與（可選）Repository 介面。
- **Manager 瘦身**：  
  - GridLayoutManager 改為持有狀態（或委託給一個 State 物件）並**委派**給 Use Case 做 canPlace、place、remove、performSwap 等計算與決策。  
  - 避免在 Manager 內寫滿業務規則，方便單測與替換。
- **可選 Repository**：  
  - 若未來要持久化或遠端同步，可定義 `WidgetLayoutRepositoryProtocol`（如 load/save layout），Use Case 與 Manager 依賴此介面，由外層注入實作（記憶體/UserDefaults/API）。
- **View 依賴抽象（可選）**：  
  - 若希望更容易替換實作或測試，可讓 View 依賴 `GridLayoutManaging` 協定而非具體 `GridLayoutManager`。

---

## 6. 總結

- **TCA**：目前 **未採用**；若要說「有 follow TCA」並不成立，需引入 State/Action/Reducer/Store/Effect 才符合。
- **Clean Architecture**：**部分符合**——Entity 層清晰、依賴方向大體正確；但缺少 Use Case 層與 Repository 抽象，且 Manager 混合狀態與業務邏輯，與 Clean 的「Use Case 獨立、依賴反轉」仍有差距。

若專案目標是「輕量、易維護的 SwiftUI 模組」，現狀的 **MVVM + Manager** 已具備單向資料流與分層；若目標是「嚴格 TCA」或「嚴格 Clean Architecture」，則需依上述建議補上對應層次與抽象。
