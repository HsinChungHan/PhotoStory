import XCTest
@testable import PhotoStoryCanvasOutput

final class OrientationTests: XCTestCase {

    func test_canvasOrientation_horizontal_aspect() {
        XCTAssertEqual(CanvasOrientation.horizontal.aspectRatio, 1.5, accuracy: 0.001)
    }

    func test_canvasOrientation_vertical_aspect() {
        XCTAssertEqual(CanvasOrientation.vertical.aspectRatio, 2.0 / 3.0, accuracy: 0.001)
    }

    func test_photoOrientation_horizontal_aspect() {
        XCTAssertEqual(PhotoOrientation.horizontal.aspectRatio, 1.5, accuracy: 0.001)
    }

    func test_photoOrientation_vertical_aspect() {
        XCTAssertEqual(PhotoOrientation.vertical.aspectRatio, 2.0 / 3.0, accuracy: 0.001)
    }
}
