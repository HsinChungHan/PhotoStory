# 03. Domain Model - 資料模型

## 目錄

- [01_entities.md](./01_entities.md) - Entity 定義
- [02_value_objects.md](./02_value_objects.md) - Value Object 定義
- [03_model_relationships.md](./03_model_relationships.md) - Model 關係圖

---

## Model 總覽

### Entity（有唯一識別碼）

| Entity | 說明 | 識別方式 |
|--------|------|----------|
| `Widget` | Widget 實體 | `id: String` |

### Value Object（無唯一識別碼）

| Value Object | 說明 | 比較方式 |
|--------------|------|----------|
| `WidgetType` | Widget 類型枚舉 | 值比較 |
| `WidgetSize` | Widget 尺寸枚舉 | 值比較 |
| `GridPosition` | 網格位置 | col + row 值比較 |
| `LayoutState` | 佈局狀態快照 | 值比較 |
| `WidgetConfig` | Widget 配置 | 值比較 |
| `WidgetStyle` | Widget 樣式 | 值比較 |
