import ComposableArchitecture
import Foundation

public struct CanvasOutputFeature: Reducer {
    private let getGridDimensions = GetGridDimensionsUseCase()
    private let computeOutputStrategy = ComputeOutputStrategyUseCase()

    public init() {}

    public struct State: Equatable {
        public var canvasConfig: CanvasConfig
        public var selectedOutputFormat: OutputFormat?
        public var gridDimensions: CanvasGridDimensions?
        public var outputStrategy: OutputStrategy?

        public init(
            canvasConfig: CanvasConfig = CanvasConfig(
                canvasOrientation: .vertical,
                photoOrientation: .horizontal
            ),
            selectedOutputFormat: OutputFormat? = nil,
            gridDimensions: CanvasGridDimensions? = nil,
            outputStrategy: OutputStrategy? = nil
        ) {
            self.canvasConfig = canvasConfig
            self.selectedOutputFormat = selectedOutputFormat
            self.gridDimensions = gridDimensions ?? CanvasGridDimensions.dimensions(
                canvasOrientation: canvasConfig.canvasOrientation,
                photoOrientation: canvasConfig.photoOrientation
            )
            self.outputStrategy = outputStrategy
        }
    }

    public enum Action: Equatable {
        case selectCanvasOrientation(CanvasOrientation)
        case selectPhotoOrientation(PhotoOrientation)
        case selectOutputFormat(OutputFormat)
        case outputRequested
    }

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
                return .none
            }
        }
    }
}
