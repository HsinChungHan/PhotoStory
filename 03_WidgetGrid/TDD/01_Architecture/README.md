# 01. Architecture - 架構設計

本 TDD 依 **Clean Architecture + TCA**：Domain 層僅使用 Feature（TCA Reducer）與 UseCase，**禁止** Manager / ViewModel。

## 目錄

- [01_architecture_overview.md](./01_architecture_overview.md) - 架構概覽與模組關係

---

## 架構簡介

PhotoStoryWidgetGrid 採用 **Clean Architecture + TCA**，適合純 UI Package。

### 架構層級

```
┌─────────────────────────────────────────────────────────────┐
│  View Layer                                                │
│  WidgetGridView, WidgetCell, GridOverlay                    │
│                          │                                  │
│                          ▼                                  │
│  Domain Layer（Feature + UseCase）                          │
│  WidgetGridFeature, PlaceWidgetUseCase, CanPlaceWidgetUseCase, ... │
│                          │                                  │
│                          ▼                                  │
│  Domain Model Layer                                         │
│  Widget, WidgetSize, WidgetType, GridPosition               │
└─────────────────────────────────────────────────────────────┘
```

### 依賴方向

```
View → Feature → UseCase → Domain Model
（禁止越層、禁止 Manager/ViewModel 作為 Domain 層）
```
