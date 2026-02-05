import ComposableArchitecture
import XCTest
@testable import PhotoStoryCanvasOutput

final class CanvasOutputFeatureTests: XCTestCase {

    func test_selectCanvasOrientation_updatesStateAndGridDimensions() {
        let store = TestStore(
            initialState: CanvasOutputFeature.State(
                canvasConfig: CanvasConfig(canvasOrientation: .vertical, photoOrientation: .horizontal)
            )
        ) {
            CanvasOutputFeature()
        }

        store.send(.selectCanvasOrientation(.horizontal)) {
            $0.canvasConfig.canvasOrientation = .horizontal
            $0.gridDimensions = CanvasGridDimensions(totalCols: 6, totalRows: 6, photoCols: 4, photoRows: 6)
        }
    }

    func test_selectPhotoOrientation_updatesStateAndGridDimensions() {
        let store = TestStore(
            initialState: CanvasOutputFeature.State(
                canvasConfig: CanvasConfig(canvasOrientation: .vertical, photoOrientation: .horizontal)
            )
        ) {
            CanvasOutputFeature()
        }

        store.send(.selectPhotoOrientation(.vertical)) {
            $0.canvasConfig.photoOrientation = .vertical
            $0.gridDimensions = CanvasGridDimensions(totalCols: 6, totalRows: 8, photoCols: 6, photoRows: 6)
        }
    }

    func test_selectOutputFormat_updatesStateAndOutputStrategy() {
        let store = TestStore(
            initialState: CanvasOutputFeature.State(
                canvasConfig: CanvasConfig(canvasOrientation: .vertical, photoOrientation: .horizontal)
            )
        ) {
            CanvasOutputFeature()
        }

        store.send(.selectOutputFormat(.inch4x6)) {
            $0.selectedOutputFormat = .inch4x6
            $0.outputStrategy = .directScale
        }
    }

    func test_selectOutputFormat_differentAspect_returnsLetterboxing() {
        let store = TestStore(
            initialState: CanvasOutputFeature.State(
                canvasConfig: CanvasConfig(canvasOrientation: .vertical, photoOrientation: .horizontal)
            )
        ) {
            CanvasOutputFeature()
        }

        let horizontalInset = (1 - (2.0/3.0) / (5.0/7.0)) / 2
        let expectedInsets = OutputEdgeInsets(top: 0, leading: horizontalInset, bottom: 0, trailing: horizontalInset)

        store.send(.selectOutputFormat(.inch5x7)) {
            $0.selectedOutputFormat = .inch5x7
            $0.outputStrategy = .letterboxing(insets: expectedInsets)
        }
    }
}
