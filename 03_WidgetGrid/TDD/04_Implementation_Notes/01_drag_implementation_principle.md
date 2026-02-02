# Widget Grid 拖動實作原理說明

## 一、目前 SwiftUI 拖動的實作方式

### 1.1 結構

- **視圖**：`WidgetGridArea` 用 `ZStack` + `ForEach(placedWidgets)` 畫出每個 Widget。
- **定位**：每個 cell 用 `.position(pos)` 把**中心點**放在算好的座標 `(x, y)`。
- **手勢**：每個 cell 掛一個 `DragGesture(minimumDistance: 10)`，並用 `.onTapGesture` 處理點擊。

### 1.2 拖動流程

1. **onChanged**：  
   - 第一次進入時：設 `draggingWidget = widget`、`isDragging = true`，並更新 `dragOffset = drag.translation`。  
   - 之後：只更新 `dragOffset`。
2. **視覺**：被拖動的 cell 用 `.offset(dragOffset)`，所以會跟著手指移動。
3. **onEnded**：用 `translation` 和 `originalPosition` 算出目標網格 `(col, row)`，呼叫 `layoutManager.remove` / `place` 更新資料，再透過 `onWidgetMoved()` 讓上層重算列表。

### 1.3 座標與放置

- `widgetPosition(for:size:)`：依網格 (col, row) 和 widget 尺寸算出 cell **中心**的 `CGPoint`。
- `calculateDropPosition(originalPosition:translation:size:)`：用 `originalPosition + translation` 反推目前中心點，再換算成網格 (col, row) 並 clamp 到合法範圍。

---

## 二、為什麼在 SwiftUI 裡容易「拖不動」

### 2.1 手勢競爭

- 同一個 View 上同時有 **TapGesture** 和 **DragGesture**。
- SwiftUI 會先判斷是否為「點擊」（短按、幾乎沒移動），容易把輕微的拖動當成 tap 吃掉，導致 `DragGesture` 的 `onChanged` 不觸發或觸發不穩定。

### 2.2 座標空間

- `.position()` 是在**父層座標**裡放中心點；`DragGesture` 的 `translation` 預設是**該 View 的局部座標**。
- 若外層有 padding、ScrollView、或不同 coordinate space，沒做 `coordinateSpace` 轉換時，`originalPosition + translation` 可能和實際螢幕位置對不齊，導致算出的網格錯誤或抖動。

### 2.3 狀態更新與視圖更新順序

- `onChanged` 裡改 `draggingWidget`、`isDragging` 會觸發 body 重算，`ForEach` 會重畫，**被拖動的那一項**可能變成「拖動中」的那個分支（例如有 `.offset(dragOffset)` 的那個）。
- 若手勢仍綁在「同一個邏輯 cell」上就沒問題；但在某些情況下，SwiftUI 可能把手勢綁到別個 View 或重建時丟失，造成拖動中斷或只觸發一次。

### 2.4 模擬器與實機差異

- 模擬器上觸控是滑鼠事件，長按、小距離拖動的辨識和實機手指不同，更容易出現「點擊被辨識、拖動沒辨識」的狀況。

---

## 三、用 Compositional Layout 的 Collection View 做拖動的好處

### 3.1 為什麼考慮 UICollectionView + Compositional Layout

- **觸控與手勢**：UIKit 的 `UICollectionView` 使用系統的 hit-test 與手勢辨識，**長按再拖動**的互動是系統級支援（例如 `UILongPressGestureRecognizer` + 內建 reordering），穩定度高。
- **佈局**：  
  - **Compositional Layout** 可以精確描述「每個 item 的尺寸與位置」，適合我們這種 4×2、且每個 widget 佔 1～4 欄×1～2 列的網格。  
  - 或使用 **自訂 `UICollectionViewLayout`**，依 `GridLayoutManager` 的 (col, row) 直接算出每個 item 的 frame，與現有邏輯一致。
- **拖動**：  
  - 若要「依 index 重新排序」：可用 `beginInteractiveMovementForItem(at:)` / `endInteractiveMovement()`，再在 `collectionView(_:moveItemAt:to:)` 裡更新資料並對應到網格位置。  
  - 若要「拖到某個網格格子」：可用長按 + 自訂 pan，用 `indexPathForItem(at:)` 或自己算「當前手指對應的 (col, row)」來決定放置位置，再更新 `GridLayoutManager`，和現在「算 drop 格子」的邏輯一致。

### 3.2 可行做法摘要

| 做法 | 說明 |
|------|------|
| **A. 內建 reordering** | `UICollectionView` 內建互動移動，在 `moveItemAt:to:` 裡把「順序」對應成我們網格的 (col, row)，並更新 `GridLayoutManager`。需要定義「順序 ↔ 網格位置」的對應。 |
| **B. 自訂長按 + Pan** | 長按開始拖動，用 pan 的 location 算目前對應的 (col, row)，顯示預覽框；放開時呼叫 `layoutManager.remove` / `place`，與現有 SwiftUI 邏輯相同，只是換成 UIKit 觸控。 |
| **C. 自訂 Layout** | 自訂 `UICollectionViewLayout`，依 `placedWidgets` 與 (col, row) 算出每個 item 的 frame；CollectionView 只負責顯示與手勢，資料與碰撞仍由 `GridLayoutManager` 管理。 |

實作上，**B + C** 最直接：Layout 負責 4×2 變動尺寸的排版，手勢用 UIKit 長按/拖動來做，避免 SwiftUI 手勢競爭與座標問題。

---

## 四、建議

- **短期**：若要保留純 SwiftUI，可嘗試  
  - 拿掉或延遲 `onTapGesture`，改用 `simultaneousGesture` 或較高的 `minimumDistance`，或  
  - 用 `LongPressGesture(minimumDuration: 0.3).sequenced(before: DragGesture())` 強制「先長按再拖」，減少與 tap 的衝突。  
  但根因仍是 SwiftUI 手勢與座標在複雜佈局下的不穩定。
- **長期**：用 **UICollectionView（Compositional 或自訂 Layout）+ UIKit 長按/拖動手勢** 來做網格與拖動，由系統處理觸控與 hit-test，再在回調裡更新 `GridLayoutManager`，是較可靠的做法。
