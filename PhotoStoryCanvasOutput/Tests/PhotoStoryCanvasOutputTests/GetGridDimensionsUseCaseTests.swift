import XCTest
@testable import PhotoStoryCanvasOutput

final class GetGridDimensionsUseCaseTests: XCTestCase {

    var sut: GetGridDimensionsUseCase!

    override func setUp() {
        super.setUp()
        sut = GetGridDimensionsUseCase()
    }

    override func tearDown() {
        sut = nil
        super.tearDown()
    }

    func test_verticalCanvas_horizontalPhoto_returnsCorrectDimensions() {
        let canvas = CanvasOrientation.vertical
        let photo = PhotoOrientation.horizontal

        let output = sut.execute(canvasOrientation: canvas, photoOrientation: photo)

        XCTAssertEqual(output.dimensions.totalCols, 6)
        XCTAssertEqual(output.dimensions.totalRows, 6)
        XCTAssertEqual(output.dimensions.photoCols, 6)
        XCTAssertEqual(output.dimensions.photoRows, 4)
    }

    func test_verticalCanvas_verticalPhoto_returnsCorrectDimensions() {
        let canvas = CanvasOrientation.vertical
        let photo = PhotoOrientation.vertical

        let output = sut.execute(canvasOrientation: canvas, photoOrientation: photo)

        XCTAssertEqual(output.dimensions.totalCols, 6)
        XCTAssertEqual(output.dimensions.totalRows, 8)
        XCTAssertEqual(output.dimensions.photoCols, 6)
        XCTAssertEqual(output.dimensions.photoRows, 6)
    }

    func test_horizontalCanvas_horizontalPhoto_returnsCorrectDimensions() {
        let canvas = CanvasOrientation.horizontal
        let photo = PhotoOrientation.horizontal

        let output = sut.execute(canvasOrientation: canvas, photoOrientation: photo)

        XCTAssertEqual(output.dimensions.totalCols, 6)
        XCTAssertEqual(output.dimensions.totalRows, 4)
        XCTAssertEqual(output.dimensions.photoCols, 6)
        XCTAssertEqual(output.dimensions.photoRows, 4)
    }

    func test_horizontalCanvas_verticalPhoto_returnsCorrectDimensions() {
        let canvas = CanvasOrientation.horizontal
        let photo = PhotoOrientation.vertical

        let output = sut.execute(canvasOrientation: canvas, photoOrientation: photo)

        XCTAssertEqual(output.dimensions.totalCols, 6)
        XCTAssertEqual(output.dimensions.totalRows, 6)
        XCTAssertEqual(output.dimensions.photoCols, 4)
        XCTAssertEqual(output.dimensions.photoRows, 6)
    }

    func test_photoRegionAspect_horizontalPhoto() {
        let dims = CanvasGridDimensions(totalCols: 6, totalRows: 6, photoCols: 6, photoRows: 4)
        let cellAspect: CGFloat = 1.5
        let photoRegionAspect = CGFloat(dims.photoCols) / CGFloat(dims.photoRows) * cellAspect
        let expected: CGFloat = 3.0 / 2.0
        XCTAssertEqual(photoRegionAspect, expected, accuracy: 0.001)
    }

    func test_photoRegionAspect_verticalPhoto() {
        let dims = CanvasGridDimensions(totalCols: 6, totalRows: 6, photoCols: 4, photoRows: 6)
        let cellAspect: CGFloat = 2.0 / 3.0
        let photoRegionAspect = CGFloat(dims.photoCols) / CGFloat(dims.photoRows) * cellAspect
        let expected: CGFloat = 2.0 / 3.0
        XCTAssertEqual(photoRegionAspect, expected, accuracy: 0.001)
    }
}
