//
//  SwapWidgetUseCaseTests.swift
//  PhotoStoryWidgetGridTests
//
//  TDD: Domain Layer - SwapWidgetUseCase（兩者互換 1:1）
//

import XCTest
@testable import PhotoStoryWidgetGrid

final class SwapWidgetUseCaseTests: XCTestCase {

    var sut: SwapWidgetUseCase!

    override func setUp() {
        super.setUp()
        sut = SwapWidgetUseCase()
    }

    override func tearDown() {
        sut = nil
        super.tearDown()
    }

    // MARK: - 兩者互換 (1:1)

    /// 驗證：weather small 與 location medium 可互換（彈性 swap：以最短距離為優先）
    /// 3×5：location 在 (0,0)、weather 在 (0,1)，拖 weather 到 (0,3) 放開 → 互換
    func test_twoWidgetSwap_weatherSmallAndLocationMedium() {
        let placeUseCase = PlaceWidgetUseCase()
        var location = Widget(type: .location, size: .medium)
        var weather = Widget(type: .weather, size: .small)
        let out1 = placeUseCase.execute(widget: weather, position: GridPosition(col: 0, row: 1), currentLayout: .empty)
        guard let layout1 = out1.updatedLayout else { XCTFail(); return }
        let out2 = placeUseCase.execute(widget: location, position: GridPosition(col: 0, row: 3), currentLayout: layout1)
        guard let layoutFinal = out2.updatedLayout else { XCTFail(); return }
        weather = layoutFinal.placedWidgets.first { $0.type == .weather }!
        location = layoutFinal.placedWidgets.first { $0.type == .location }!

        let dropPosition = GridPosition(col: 0, row: 3)
        let output = sut.execute(dragging: weather, dropPosition: dropPosition, currentLayout: layoutFinal)

        XCTAssertTrue(output.swapped)
        guard let updatedLayout = output.updatedLayout else { XCTFail(); return }
        let updatedWeather = updatedLayout.placedWidgets.first { $0.id == weather.id }!
        let updatedLocation = updatedLayout.placedWidgets.first { $0.id == location.id }!
        // 雙方都須移動，最短距離可能為 weather→(0,0)、location→(0,2)
        XCTAssertNotEqual(updatedWeather.position, GridPosition(col: 0, row: 1))
        XCTAssertNotEqual(updatedLocation.position, GridPosition(col: 0, row: 3))
    }

    /// 驗證：A(小) 進 B 空間、B(大) 涵蓋 A 空間
    /// 3×5：location 2x1 在 (0,0)、weather 1x1 在 (1,1)，拖 weather 到 (1,0) 放開
    /// A=weather 進 B 的空間 (0,0)-(1,0)，最小距離選 (1,0)；B=location 涵蓋 A 的 (1,1)，選 (0,1)
    func test_twoWidgetSwap_smallWidgetDroppedOnRightHalf_aInBSpace_bCoversA() {
        let placeUseCase = PlaceWidgetUseCase()
        var location = Widget(type: .location, size: .medium)
        var weather = Widget(type: .weather, size: .small)
        let out1 = placeUseCase.execute(widget: location, position: GridPosition(col: 0, row: 0), currentLayout: .empty)
        guard let layout1 = out1.updatedLayout else { XCTFail(); return }
        let out2 = placeUseCase.execute(widget: weather, position: GridPosition(col: 1, row: 1), currentLayout: layout1)
        guard let layout = out2.updatedLayout else { XCTFail(); return }
        location = layout.placedWidgets.first { $0.type == .location }!
        weather = layout.placedWidgets.first { $0.type == .weather }!

        let dropPosition = GridPosition(col: 1, row: 0)
        let output = sut.execute(dragging: weather, dropPosition: dropPosition, currentLayout: layout)

        XCTAssertTrue(output.swapped)
        let updatedWeather = output.updatedLayout!.placedWidgets.first { $0.id == weather.id }!
        let updatedLocation = output.updatedLayout!.placedWidgets.first { $0.id == location.id }!
        // A(weather) 進 B 空間，最小距離→(1,0)；B(location) 涵蓋 A 的 (1,1)→(0,1)
        XCTAssertEqual(updatedWeather.position, GridPosition(col: 1, row: 0))
        XCTAssertEqual(updatedLocation.position, GridPosition(col: 0, row: 1))
    }

    /// 驗證：彈性 swap - 雙方都須移動，以最短距離為優先
    /// 3×5：story large (2x2) 在 (1,1)、weather small (1x1) 在 (1,0)
    /// 拖 story 到 (1,0) 放開 → 雙方移動，如 story→(1,0)、weather→(0,1) 或 story→(0,1)、weather→(0,0)
    func test_twoWidgetSwap_largeDraggingToSmallTarget_flexiblePlacementByShortestDistance() {
        let placeUseCase = PlaceWidgetUseCase()
        var story = Widget(type: .story, size: .large)
        var weather = Widget(type: .weather, size: .small)
        let out1 = placeUseCase.execute(widget: story, position: GridPosition(col: 1, row: 1), currentLayout: .empty)
        guard let layout1 = out1.updatedLayout else { XCTFail(); return }
        let out2 = placeUseCase.execute(widget: weather, position: GridPosition(col: 1, row: 0), currentLayout: layout1)
        guard let layout = out2.updatedLayout else { XCTFail(); return }
        story = layout.placedWidgets.first { $0.type == .story }!
        weather = layout.placedWidgets.first { $0.type == .weather }!

        let dropPosition = GridPosition(col: 1, row: 0)
        let output = sut.execute(dragging: story, dropPosition: dropPosition, currentLayout: layout)

        XCTAssertTrue(output.swapped)
        guard let updatedLayout = output.updatedLayout else { XCTFail(); return }
        let updatedStory = updatedLayout.placedWidgets.first { $0.id == story.id }!
        let updatedWeather = updatedLayout.placedWidgets.first { $0.id == weather.id }!
        // story 2x2 可去 (0,1) 或 (1,0)，weather 可去 (0,0) 或 (0,1)，雙方都須移動
        XCTAssertNotNil(updatedStory.position)
        XCTAssertNotNil(updatedWeather.position)
        XCTAssertNotEqual(updatedStory.position, GridPosition(col: 1, row: 1))
        XCTAssertNotEqual(updatedWeather.position, GridPosition(col: 1, row: 0))
    }

    /// 驗證：story 2x2 與 weather 1x1 在 (2,0) 可 swap（彈性：story 無法放 (2,0) 會超出邊界，但可找其他位置）
    /// 3×5：story 在 (0,0)、weather 在 (2,0)，拖 story 到 (2,0) 放開 → 彈性 swap 成功
    func test_twoWidgetSwap_storyLargeAndWeatherAtCol2_flexibleSwapSucceeds() {
        let placeUseCase = PlaceWidgetUseCase()
        var story = Widget(type: .story, size: .large)
        var weather = Widget(type: .weather, size: .small)
        let out1 = placeUseCase.execute(widget: story, position: GridPosition(col: 0, row: 0), currentLayout: .empty)
        guard let layout1 = out1.updatedLayout else { XCTFail(); return }
        let out2 = placeUseCase.execute(widget: weather, position: GridPosition(col: 2, row: 0), currentLayout: layout1)
        guard let layout = out2.updatedLayout else { XCTFail(); return }
        story = layout.placedWidgets.first { $0.type == .story }!
        weather = layout.placedWidgets.first { $0.type == .weather }!

        let dropPosition = GridPosition(col: 2, row: 0)
        let output = sut.execute(dragging: story, dropPosition: dropPosition, currentLayout: layout)

        XCTAssertTrue(output.swapped)
        guard let updatedLayout = output.updatedLayout else { XCTFail(); return }
        let updatedStory = updatedLayout.placedWidgets.first { $0.id == story.id }!
        let updatedWeather = updatedLayout.placedWidgets.first { $0.id == weather.id }!
        // story 可去 (0,1) 或 (1,0)，weather 可去 (0,0)，雙方都須移動
        XCTAssertNotEqual(updatedStory.position, GridPosition(col: 0, row: 0))
        XCTAssertNotEqual(updatedWeather.position, GridPosition(col: 2, row: 0))
    }

    /// 驗證：彈性 swap - 即使拖曳無法放在目標位置，仍可找到其他合法配對
    /// weather 在 (2,0)、story 在 (0,0)、location 在 (0,2)，拖 weather 到 (1,1)（story 內）
    /// 彈性 swap 成功，雙方皆移動
    func test_twoWidgetSwap_flexibleFindsAlternativePlacement() {
        let placeUseCase = PlaceWidgetUseCase()
        var story = Widget(type: .story, size: .large)
        var weather = Widget(type: .weather, size: .small)
        let location = Widget(type: .location, size: .medium)
        let out1 = placeUseCase.execute(widget: story, position: GridPosition(col: 0, row: 0), currentLayout: .empty)
        guard let layout1 = out1.updatedLayout else { XCTFail(); return }
        let out2 = placeUseCase.execute(widget: location, position: GridPosition(col: 0, row: 2), currentLayout: layout1)
        guard let layout2 = out2.updatedLayout else { XCTFail(); return }
        let out3 = placeUseCase.execute(widget: weather, position: GridPosition(col: 2, row: 0), currentLayout: layout2)
        guard let layout = out3.updatedLayout else { XCTFail(); return }
        story = layout.placedWidgets.first { $0.type == .story }!
        weather = layout.placedWidgets.first { $0.type == .weather }!

        let dropPosition = GridPosition(col: 1, row: 1)
        let output = sut.execute(dragging: weather, dropPosition: dropPosition, currentLayout: layout)

        XCTAssertTrue(output.swapped)
        let updatedStory = output.updatedLayout!.placedWidgets.first { $0.id == story.id }!
        let updatedWeather = output.updatedLayout!.placedWidgets.first { $0.id == weather.id }!
        XCTAssertNotEqual(updatedStory.position, GridPosition(col: 0, row: 0))
        XCTAssertNotEqual(updatedWeather.position, GridPosition(col: 2, row: 0))
    }
}
