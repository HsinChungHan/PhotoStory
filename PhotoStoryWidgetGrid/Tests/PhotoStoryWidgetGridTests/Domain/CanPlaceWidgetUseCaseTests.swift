//
//  CanPlaceWidgetUseCaseTests.swift
//  PhotoStoryWidgetGridTests
//
//  TDD: Domain Layer - CanPlaceWidgetUseCase
//

import XCTest
@testable import PhotoStoryWidgetGrid

final class CanPlaceWidgetUseCaseTests: XCTestCase {
    
    var sut: CanPlaceWidgetUseCase!
    
    override func setUp() {
        super.setUp()
        sut = CanPlaceWidgetUseCase()
    }
    
    override func tearDown() {
        sut = nil
        super.tearDown()
    }
    
    // MARK: - 空網格
    
    func test_emptyLayout_placeS_at00_returnsTrue() {
        let layout = LayoutState.empty
        let widget = Widget(type: .weather, size: .small)
        let position = GridPosition(col: 0, row: 0)
        
        let output = sut.execute(widget: widget, position: position, currentLayout: layout)
        
        XCTAssertTrue(output.canPlace)
    }
    
    func test_emptyLayout_placeL_at00_returnsTrue() {
        let layout = LayoutState.empty
        let widget = Widget(type: .colorPalette, size: .large)
        let position = GridPosition(col: 0, row: 0)
        
        let output = sut.execute(widget: widget, position: position, currentLayout: layout)
        
        XCTAssertTrue(output.canPlace)
    }
    
    func test_emptyLayout_placeXL_at00_returnsFalse() {
        let layout = LayoutState.empty
        let widget = Widget(type: .story, size: .extraLarge) // 4x2，col 12 會超出右邊 (12+4>15)
        let position = GridPosition(col: 12, row: 0)
        
        let output = sut.execute(widget: widget, position: position, currentLayout: layout)
        
        XCTAssertFalse(output.canPlace)
    }
    
    // MARK: - 邊界（15×15 網格）
    
    func test_LWidget_atCol14_exceedsRight_returnsFalse() {
        let layout = LayoutState.empty
        let widget = Widget(type: .colorPalette, size: .large) // 2x2，col 14 會超出右邊 (14+2>15)
        let position = GridPosition(col: 14, row: 0)
        
        let output = sut.execute(widget: widget, position: position, currentLayout: layout)
        
        XCTAssertFalse(output.canPlace)
    }
    
    func test_MWidget_atCol14_exceedsRight_returnsFalse() {
        let layout = LayoutState.empty
        let widget = Widget(type: .location, size: .medium) // 2 cols，col 14 會超出 (14+2>15)
        let position = GridPosition(col: 14, row: 0)
        
        let output = sut.execute(widget: widget, position: position, currentLayout: layout)
        
        XCTAssertFalse(output.canPlace)
    }
    
    func test_XLWidget_atRow14_exceedsBottom_returnsFalse() {
        let layout = LayoutState.empty
        let widget = Widget(type: .story, size: .large) // 2x2，row 14 會超出底部 (14+2>15)
        let position = GridPosition(col: 0, row: 14)
        
        let output = sut.execute(widget: widget, position: position, currentLayout: layout)
        
        XCTAssertFalse(output.canPlace)
    }
    
    // MARK: - 碰撞
    
    func test_positionOccupied_returnsFalse() {
        let placeUseCase = PlaceWidgetUseCase()
        let existingWidget = Widget(type: .location, size: .medium)
        let layout = placeUseCase.execute(widget: existingWidget, position: GridPosition(col: 0, row: 0), currentLayout: .empty).updatedLayout!
        
        let newWidget = Widget(type: .datetime, size: .medium)
        let output = sut.execute(widget: newWidget, position: GridPosition(col: 0, row: 0), currentLayout: layout)
        
        XCTAssertFalse(output.canPlace)
    }
    
    func test_excludingWidgetId_sameWidgetAtPosition_returnsTrue() {
        let placeUseCase = PlaceWidgetUseCase()
        let widget = Widget(type: .location, size: .medium)
        guard let layout = placeUseCase.execute(widget: widget, position: GridPosition(col: 0, row: 0), currentLayout: .empty).updatedLayout else {
            XCTFail("place should succeed")
            return
        }
        let output = sut.execute(widget: widget, position: GridPosition(col: 0, row: 0), currentLayout: layout, excludingWidgetId: widget.id)
        XCTAssertTrue(output.canPlace)
    }
}
