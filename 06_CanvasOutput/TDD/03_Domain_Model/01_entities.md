# Entity 定義

## 1. 本模組無 Entity

Canvas Output 模組為**純設定與計算**導向，不涉及需唯一識別碼的業務物件。

| 判斷依據 | 本模組 |
|----------|--------|
| 有唯一識別碼？ | ❌ 無 |
| 需要追蹤狀態變化？ | 由 Feature State 管理 |
| 業務語意上是「一個東西」？ | CanvasConfig、OutputFormat 為設定值，非 Entity |

---

## 2. 與其他模組的 Entity 關係

| 模組 | Entity | 本模組使用方式 |
|------|--------|----------------|
| PhotoStoryWidgetGrid | `Widget` | 輸出時需渲染 Widget 列表，由主 App 或 RenderOutputUseCase 整合 |
| PhotoStoryWidgetEditor | `Widget` | 同上 |

本模組的 **CanvasConfig**、**OutputFormat**、**CanvasGridDimensions** 皆為 **Value Object**，透過值比較，無唯一識別碼。

---

*章節結束*