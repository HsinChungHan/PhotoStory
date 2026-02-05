import XCTest
@testable import PhotoStoryCanvasOutput

final class OutputFormatTests: XCTestCase {

    func test_inch4x6_aspectRatio() {
        let format = OutputFormat.inch4x6
        XCTAssertEqual(format.aspectRatio, 2.0 / 3.0, accuracy: 0.001)
    }

    func test_inch6x4_aspectRatio() {
        let format = OutputFormat.inch6x4
        XCTAssertEqual(format.aspectRatio, 3.0 / 2.0, accuracy: 0.001)
    }

    func test_inch5x7_aspectRatio() {
        let format = OutputFormat.inch5x7
        XCTAssertEqual(format.aspectRatio, 5.0 / 7.0, accuracy: 0.001)
    }

    func test_inch8x10_aspectRatio() {
        let format = OutputFormat.inch8x10
        XCTAssertEqual(format.aspectRatio, 4.0 / 5.0, accuracy: 0.001)
    }

    func test_inch4x6_dimensionsInch() {
        let format = OutputFormat.inch4x6
        let dims = format.dimensionsInch
        XCTAssertEqual(dims.width, 4)
        XCTAssertEqual(dims.height, 6)
    }

    func test_inch5x7_dimensionsInch() {
        let format = OutputFormat.inch5x7
        let dims = format.dimensionsInch
        XCTAssertEqual(dims.width, 5)
        XCTAssertEqual(dims.height, 7)
    }
}
