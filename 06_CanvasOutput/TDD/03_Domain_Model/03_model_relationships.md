# 模型關係圖

## 1. 語意化關係圖

```
CanvasConfig
    ├── references CanvasOrientation
    └── references PhotoOrientation

GetGridDimensionsUseCase
    ├── input: CanvasConfig (or canvasOrientation + photoOrientation)
    └── output: CanvasGridDimensions

ComputeOutputStrategyUseCase
    ├── input: canvasAspect (from CanvasOrientation), OutputFormat
    └── output: OutputStrategy

OutputFormat
    └── (standalone, defines aspect and dimensions)

CanvasGridDimensions
    └── (standalone, defines grid layout)
```

---

## 2. 標準 UML 關係

```
CanvasConfig -- CanvasOrientation : uses
CanvasConfig -- PhotoOrientation : uses
CanvasGridDimensions *-- (derived from) CanvasConfig : computed from
OutputStrategy *-- OutputFormat : computed from
```

---

## 3. 關係說明表格

| 語意化關係 | 標準 UML | 說明 | 實作方式 |
|------------|----------|------|----------|
| CanvasConfig references CanvasOrientation | Association | Canvas 方向設定 | 屬性引用 |
| CanvasConfig references PhotoOrientation | Association | 照片方向設定 | 屬性引用 |
| CanvasGridDimensions computed from CanvasConfig | Dependency | 由 GetGridDimensionsUseCase 依 config 查表 | UseCase 輸入 config，輸出 dimensions |
| OutputStrategy computed from OutputFormat | Dependency | 由 ComputeOutputStrategyUseCase 依 format 與 aspect 計算 | UseCase 輸入 format，輸出 strategy |

---

*章節結束*