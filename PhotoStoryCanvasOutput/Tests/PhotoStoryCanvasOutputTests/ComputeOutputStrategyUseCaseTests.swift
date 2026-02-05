import XCTest
@testable import PhotoStoryCanvasOutput

final class ComputeOutputStrategyUseCaseTests: XCTestCase {

    var sut: ComputeOutputStrategyUseCase!

    override func setUp() {
        super.setUp()
        sut = ComputeOutputStrategyUseCase()
    }

    func test_sameAspect_returnsDirectScale() {
        let canvasAspect = 2.0 / 3.0
        let format = OutputFormat.inch4x6

        let output = sut.execute(canvasAspect: canvasAspect, outputFormat: format)

        if case .directScale = output.strategy {
            // Pass
        } else {
            XCTFail("Expected directScale, got \(output.strategy)")
        }
    }

    func test_canvasHorizontal_format6x4_returnsDirectScale() {
        let canvasAspect = 3.0 / 2.0
        let format = OutputFormat.inch6x4

        let output = sut.execute(canvasAspect: canvasAspect, outputFormat: format)

        if case .directScale = output.strategy {
            // Pass
        } else {
            XCTFail("Expected directScale, got \(output.strategy)")
        }
    }

    func test_differentAspect_returnsLetterboxing() {
        let canvasAspect = 2.0 / 3.0
        let format = OutputFormat.inch5x7

        let output = sut.execute(canvasAspect: canvasAspect, outputFormat: format)

        if case .letterboxing(let insets) = output.strategy {
            XCTAssertTrue(insets.top > 0 || insets.leading > 0 || insets.bottom > 0 || insets.trailing > 0)
        } else {
            XCTFail("Expected letterboxing when aspects differ, got \(output.strategy)")
        }
    }

    func test_differentAspect_preferCrop_returnsCrop() {
        let canvasAspect = 2.0 / 3.0
        let format = OutputFormat.inch8x10

        let output = sut.execute(
            canvasAspect: canvasAspect,
            outputFormat: format,
            preferLetterboxing: false
        )

        if case .crop(let cropRect) = output.strategy {
            XCTAssertTrue(cropRect.width > 0 && cropRect.height > 0)
        } else {
            XCTFail("Expected crop when preferLetterboxing=false, got \(output.strategy)")
        }
    }
}
