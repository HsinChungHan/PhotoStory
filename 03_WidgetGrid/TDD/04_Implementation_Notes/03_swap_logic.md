# Swap 邏輯（SwapWidgetUseCase）

本文件依 **codebase 實作** 描述 Swap 邏輯，供 TDD 與維護參考。

---

## 1. Swap 定義

當用戶將 Widget A 拖曳到 Widget B 上放開時，觸發**兩者互換**。定義如下：

### 1.1 當 A 比 B 小（以 cellCount 比較）

| 角色 | 規則 |
|------|------|
| **A widget（較小）** | 移動到 B widget 原本佔據的空間裡；若有多個可放位置，取與 A 原位置 **Manhattan 距離最小** 者 |
| **B widget（較大）** | 涵蓋原本 A widget 佔據的空間（B 的 footprint 必須包含 A 的舊位置） |

### 1.2 當兩者同尺寸

- **直接位置交換**：A → B 原位置，B → A 原位置

### 1.3 目標偵測

- 使用 `LayoutState.widget(overlappingPosition:size:excludingWidgetId:)` 檢查**整個 footprint** 是否與其他 widget 重疊
- `effectiveScale` 預設 0.85：僅檢查中心 85% 區域，提升落點精確性

---

## 2. SwapWidgetUseCase API

| 方法 | 說明 |
|------|------|
| `canSwap(dragging:dropPosition:currentLayout:)` | 檢查是否可 swap |
| `execute(dragging:dropPosition:currentLayout:)` | 執行 swap，回傳 SwapWidgetOutput |

### 2.1 SwapWidgetOutput

| 欄位 | 類型 | 說明 |
|------|------|------|
| `swapped` | `Bool` | 是否成功 swap |
| `updatedLayout` | `LayoutState?` | 更新後的佈局 |

---

## 3. 演算法流程

```
1. 取得 target = layout.widget(overlappingPosition: dropPosition, size: dragging.size, excludingWidgetId: dragging.id)
2. 若無 target → 不可 swap
3. 若 dragCells == targetCells → 同尺寸直接交換
4. 否則：A = 較小者，B = 較大者
   a. 枚舉 B 的所有可能新位置（涵蓋 A 空間）
   b. 對每個 B 位置，找 A 在 B 原空間內、不與 B 重疊、與 A 原位置最小距離的位置
   c. 取 A 距離最小的 (A_pos, B_pos) 配對
5. 更新 placedWidgets，重建 grid
```

---

## 4. 輔助方法

| 方法 | 說明 |
|------|------|
| `findBestAPosition` | A 在 B 空間內的最佳位置：與 A 原位置最小距離，且不與 B 新位置重疊 |
| `enumerateBPositions` | B 涵蓋 A 空間的所有可能位置 |
| `overlaps` | 檢查兩矩形是否重疊 |

---

## 5. 與拖曳流程整合

- **dragMoved**：`isValidPosition = canPlace || canSwap`（任一為 true 即有效）
- **dragEnded**：`swapExecute` 優先於 `placeExecute`；若 swap 成功則不呼叫 PlaceWidgetUseCase

---

*章節結束*
