//
//  PlaceWidgetUseCaseTests.swift
//  PhotoStoryWidgetGridTests
//
//  TDD: Domain Layer - PlaceWidgetUseCase
//

import XCTest
@testable import PhotoStoryWidgetGrid

final class PlaceWidgetUseCaseTests: XCTestCase {
    
    var sut: PlaceWidgetUseCase!
    
    override func setUp() {
        super.setUp()
        sut = PlaceWidgetUseCase()
    }
    
    override func tearDown() {
        sut = nil
        super.tearDown()
    }
    
    func test_emptyLayout_placeS_at00_placedTrue() {
        let widget = Widget(type: .weather, size: .small)
        let position = GridPosition(col: 0, row: 0)
        
        let output = sut.execute(widget: widget, position: position, currentLayout: .empty)
        
        XCTAssertTrue(output.placed)
        XCTAssertNotNil(output.updatedLayout)
        XCTAssertEqual(output.updatedLayout?.grid[0][0], widget.id)
        XCTAssertEqual(output.updatedLayout?.usedCells, 1)
    }
    
    func test_emptyLayout_placeM_at00_placedTrue() {
        let widget = Widget(type: .location, size: .medium)
        let position = GridPosition(col: 0, row: 0)
        
        let output = sut.execute(widget: widget, position: position, currentLayout: .empty)
        
        XCTAssertTrue(output.placed)
        XCTAssertEqual(output.updatedLayout?.grid[0][0], widget.id)
        XCTAssertEqual(output.updatedLayout?.grid[0][1], widget.id)
        XCTAssertEqual(output.updatedLayout?.usedCells, 2)
    }
    
    func test_invalidPosition_returnsPlacedFalse() {
        let widget = Widget(type: .colorPalette, size: .large) // 2x2，col 14 會超出右邊 (14+2>15)
        let position = GridPosition(col: 14, row: 0)
        
        let output = sut.execute(widget: widget, position: position, currentLayout: .empty)
        
        XCTAssertFalse(output.placed)
        XCTAssertNil(output.updatedLayout)
    }
    
    func test_positionOccupied_returnsPlacedFalse() {
        let existing = Widget(type: .location, size: .medium)
        let layout = sut.execute(widget: existing, position: GridPosition(col: 0, row: 0), currentLayout: .empty).updatedLayout!
        
        let newWidget = Widget(type: .datetime, size: .medium)
        let output = sut.execute(widget: newWidget, position: GridPosition(col: 0, row: 0), currentLayout: layout)
        
        XCTAssertFalse(output.placed)
    }
    
    func test_moveWidget_sameWidgetNewPosition_updatesLayout() {
        var widget = Widget(type: .location, size: .medium)
        let layout0 = sut.execute(widget: widget, position: GridPosition(col: 0, row: 0), currentLayout: .empty).updatedLayout!
        widget = layout0.placedWidgets.first { $0.id == widget.id }!
        
        let output = sut.execute(widget: widget, position: GridPosition(col: 0, row: 2), currentLayout: layout0)
        
        XCTAssertTrue(output.placed)
        XCTAssertEqual(output.updatedLayout?.grid[0][0], nil)
        XCTAssertEqual(output.updatedLayout?.grid[0][1], nil)
        XCTAssertEqual(output.updatedLayout?.grid[2][0], widget.id)
        XCTAssertEqual(output.updatedLayout?.grid[2][1], widget.id)
    }
}
