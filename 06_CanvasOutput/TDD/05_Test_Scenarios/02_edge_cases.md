# 邊界情況測試

## 1. Grid 維度邊界

### 1.1 橫向 Canvas + 橫向照片（無 Widget 區）

| Test ID | 場景 | 操作 | 預期結果 |
|---------|------|------|----------|
| EDGE-001 | 橫向 + 橫向 | 查表 | totalRows=4，照片=全 Canvas，無 Widget 區 |
| EDGE-002 | 需 Widget 區 | 橫向 + 橫向組合 | 可採用擴展 grid（9×6）或限制此組合 |

### 1.2 維度一致性

| Test ID | 場景 | 操作 | 預期結果 |
|---------|------|------|----------|
| EDGE-010 | 變更方向 | 先豎向+橫向，改為橫向+豎向 | gridDimensions 正確更新 |
| EDGE-011 | 連續變更 | 快速切換方向 | 最終 state 與最後一次選擇一致 |

---

## 2. 輸出策略邊界

### 2.1 輸出格式與 Canvas 差異過大

| Test ID | 場景 | 操作 | 預期結果 |
|---------|------|------|----------|
| EDGE-020 | Canvas 2:3 + 6×4 (3:2) | 選擇 6×4 | 建議 Letterboxing，避免過度裁切 |
| EDGE-021 | 差異過大時 Crop | 若採用 Crop | 裁切比例合理，保留中心 |

### 2.2 未選擇輸出格式

| Test ID | 場景 | 操作 | 預期結果 |
|---------|------|------|----------|
| EDGE-030 | selectedOutputFormat = nil | 點擊輸出 | 提示先選擇格式，或使用預設 |
| EDGE-031 | 預設格式 | 未選擇時 | 可預設為 4×6 |

---

## 3. 使用者變更 Canvas 方向

| Test ID | 場景 | 操作 | 預期結果 |
|---------|------|------|----------|
| EDGE-040 | 已有佈局 | 變更 Canvas 方向 | 需確認是否清空或轉換現有佈局 |
| EDGE-041 | 清空佈局 | 使用者確認清空 | widgets、layoutState 重置 |
| EDGE-042 | 轉換佈局 | 使用者確認轉換 | 嘗試映射現有 Widget 到新 grid（若可行） |

---

## 4. 輸出解析度邊界

| Test ID | 場景 | 操作 | 預期結果 |
|---------|------|------|----------|
| EDGE-050 | 300 DPI 4×6 | 計算像素 | 1200×1800 |
| EDGE-051 | 72 DPI 4×6 | 計算像素 | 288×432 |
| EDGE-052 | 單格像素 | totalCols=6, totalRows=6 | cellW_px=200, cellH_px=300 |

---

## 5. 照片比例不變形驗證

| Test ID | 場景 | 操作 | 預期結果 |
|---------|------|------|----------|
| EDGE-060 | 各組合 | 輸出後檢查照片區 | 照片區維持 3:2 或 2:3 |
| EDGE-061 | Letterboxing | 輸出後檢查 | Canvas 等比縮小，無 stretch |
| EDGE-062 | Crop | 輸出後檢查 | 裁切後照片區比例仍正確 |

---

## 6. 測試資料

### 6.1 標準測試 Config

```swift
let testConfigs: [(CanvasOrientation, PhotoOrientation)] = [
    (.vertical, .horizontal),
    (.vertical, .vertical),
    (.horizontal, .horizontal),
    (.horizontal, .vertical),
]

let testFormats: [OutputFormat] = [
    .inch4x6,
    .inch5x7,
    .inch8x10,
    .inch6x4,
]
```

### 6.2 aspect 比對

```swift
// 浮點數比較需考慮誤差
func assertAspectEqual(_ a: CGFloat, _ b: CGFloat, tolerance: CGFloat = 0.001) {
    XCTAssertEqual(a, b, accuracy: tolerance)
}
```

---

*章節結束*