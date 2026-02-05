# Feature State & Action (TCA)

本章節依 **TDD rules** 要求：每個 Feature 須定義 **State、Action、Reducer**，且**禁止**以 Manager 的 `@Published` + 方法取代。

---

## 1. CanvasOutputFeature State

### 1.1 State 結構

| 欄位 | 類型 | 說明 |
|------|------|------|
| `canvasConfig` | `CanvasConfig` | Canvas 與照片方向設定 |
| `selectedOutputFormat` | `OutputFormat?` | 當前選中的輸出格式（可為 nil） |
| `gridDimensions` | `CanvasGridDimensions?` | 依 config 查表得到的 Grid 維度 |
| `outputStrategy` | `OutputStrategy?` | 依 format 與 canvasAspect 計算的輸出策略 |

### 1.2 約束

- State 為**不可變**；更新時建立新實例（TCA 模式）。
- State **不保存 DTO**，不依賴 Client / Repository / API（本 Feature 為純 UI）。

---

## 2. CanvasOutputFeature Action

### 2.1 Action 枚舉

| Action | 參數 | 說明 | 觸發 UseCase |
|--------|------|------|--------------|
| `selectCanvasOrientation` | `CanvasOrientation` | 選擇 Canvas 方向 | GetGridDimensionsUseCase |
| `selectPhotoOrientation` | `PhotoOrientation` | 選擇照片方向 | GetGridDimensionsUseCase |
| `selectOutputFormat` | `OutputFormat` | 選擇輸出格式 | ComputeOutputStrategyUseCase |
| `outputRequested` | — | 請求輸出 | RenderOutputUseCase（可選） |

### 2.2 內部 Action（UseCase 回傳，可選）

| Action | 說明 |
|--------|------|
| `getGridDimensionsResponse` | GetGridDimensionsUseCase 回傳 |
| `computeOutputStrategyResponse` | ComputeOutputStrategyUseCase 回傳 |
| `renderOutputResponse` | RenderOutputUseCase 回傳（可選） |

---

## 3. Action → UseCase 對照

| Action | 呼叫 UseCase | 說明 |
|--------|--------------|------|
| `selectCanvasOrientation` | GetGridDimensionsUseCase | 更新 canvasConfig，查表更新 gridDimensions |
| `selectPhotoOrientation` | GetGridDimensionsUseCase | 更新 canvasConfig，查表更新 gridDimensions |
| `selectOutputFormat` | ComputeOutputStrategyUseCase | 更新 selectedOutputFormat，計算 outputStrategy |
| `outputRequested` | RenderOutputUseCase | 渲染輸出，回調主 App（可選） |

---

## 4. Reducer 邏輯概要

- **Reducer**：`(State, Action) -> (State, Effect<Action>)`
- 所有業務邏輯（查表、策略計算）皆在 **UseCase** 內執行；Reducer 僅負責呼叫 UseCase、以 Output 更新 State、必要時發送 Effect（如 onOutputComplete 回調給主 App）。

---

## 5. 與主 App 的 Effect 回調

```swift
// 主 App 建立 Store 時可傳入
CanvasOutputFeature(
    onOutputComplete: { [weak app] imageData in
        app?.saveOrShareOutput(imageData)
    }
)
```

---

## 6. Swift 定義範例

```swift
public struct CanvasOutputFeature: Reducer {
    public struct State: Equatable {
        public var canvasConfig: CanvasConfig
        public var selectedOutputFormat: OutputFormat?
        public var gridDimensions: CanvasGridDimensions?
        public var outputStrategy: OutputStrategy?
        
        public init(
            canvasConfig: CanvasConfig = CanvasConfig(canvasOrientation: .vertical, photoOrientation: .horizontal),
            selectedOutputFormat: OutputFormat? = nil,
            gridDimensions: CanvasGridDimensions? = nil,
            outputStrategy: OutputStrategy? = nil
        ) {
            self.canvasConfig = canvasConfig
            self.selectedOutputFormat = selectedOutputFormat
            self.gridDimensions = gridDimensions
            self.outputStrategy = outputStrategy
        }
    }
    
    public enum Action: Equatable {
        case selectCanvasOrientation(CanvasOrientation)
        case selectPhotoOrientation(PhotoOrientation)
        case selectOutputFormat(OutputFormat)
        case outputRequested
    }
    
    private let getGridDimensions = GetGridDimensionsUseCase()
    private let computeOutputStrategy = ComputeOutputStrategyUseCase()
    
    public var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case let .selectCanvasOrientation(orientation):
                state.canvasConfig.canvasOrientation = orientation
                let output = getGridDimensions.execute(
                    canvasOrientation: state.canvasConfig.canvasOrientation,
                    photoOrientation: state.canvasConfig.photoOrientation
                )
                state.gridDimensions = output.dimensions
                return .none
                
            case let .selectPhotoOrientation(orientation):
                state.canvasConfig.photoOrientation = orientation
                let output = getGridDimensions.execute(
                    canvasOrientation: state.canvasConfig.canvasOrientation,
                    photoOrientation: state.canvasConfig.photoOrientation
                )
                state.gridDimensions = output.dimensions
                return .none
                
            case let .selectOutputFormat(format):
                state.selectedOutputFormat = format
                let canvasAspect = state.canvasConfig.canvasOrientation.aspectRatio
                let output = computeOutputStrategy.execute(
                    canvasAspect: canvasAspect,
                    outputFormat: format
                )
                state.outputStrategy = output.strategy
                return .none
                
            case .outputRequested:
                // 可呼叫 RenderOutputUseCase，發送 Effect
                return .none
            }
        }
    }
}
```

---

*章節結束*