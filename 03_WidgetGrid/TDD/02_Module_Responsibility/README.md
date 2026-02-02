# 02. Module Responsibility - 模組職責

本 TDD 依 **Clean Architecture + TCA**：Domain 層僅使用 Feature（TCA Reducer）與 UseCase，**禁止** Manager / ViewModel。

## 目錄

- [01_views.md](./01_views.md) - View 模組職責
- [02_feature_and_usecase.md](./02_feature_and_usecase.md) - Feature 與 UseCase 模組職責
- [03_models.md](./03_models.md) - Domain Model 模組職責

---

## 模組總覽

| 層級 | 模組數量 | 主要模組 |
|------|----------|----------|
| View Layer | 4 | WidgetGridView, WidgetCell, GridOverlay, DragPreview |
| Domain Layer | Feature 1 + UseCase 多個 | WidgetGridFeature, PlaceWidgetUseCase, RemoveWidgetUseCase, CanPlaceWidgetUseCase, LayoutWidgetsUseCase |
| Domain Model Layer | 6 | Widget, WidgetSize, WidgetType, GridPosition, LayoutState, WidgetConfig |
| Utils | 2 | TextTruncation, GridCalculations |
