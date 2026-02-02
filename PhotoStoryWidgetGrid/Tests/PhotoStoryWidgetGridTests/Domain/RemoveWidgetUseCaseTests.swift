//
//  RemoveWidgetUseCaseTests.swift
//  PhotoStoryWidgetGridTests
//
//  TDD: Domain Layer - RemoveWidgetUseCase
//

import XCTest
@testable import PhotoStoryWidgetGrid

final class RemoveWidgetUseCaseTests: XCTestCase {
    
    var sut: RemoveWidgetUseCase!
    var placeUseCase: PlaceWidgetUseCase!
    
    override func setUp() {
        super.setUp()
        sut = RemoveWidgetUseCase()
        placeUseCase = PlaceWidgetUseCase()
    }
    
    override func tearDown() {
        placeUseCase = nil
        sut = nil
        super.tearDown()
    }
    
    func test_removePlacedWidget_clearsGrid() {
        let widget = Widget(type: .location, size: .medium)
        let layout = placeUseCase.execute(widget: widget, position: GridPosition(col: 0, row: 0), currentLayout: .empty).updatedLayout!
        
        let output = sut.execute(widget: widget, currentLayout: layout)
        
        XCTAssertEqual(output.updatedLayout.grid[0][0], nil)
        XCTAssertEqual(output.updatedLayout.grid[0][1], nil)
        XCTAssertEqual(output.updatedLayout.placedWidgets.count, 0)
        XCTAssertEqual(output.updatedLayout.usedCells, 0)
    }
    
    func test_removePlacedWidget_updatesUsedCells() {
        let widget = Widget(type: .colorPalette, size: .large)
        let layout = placeUseCase.execute(widget: widget, position: GridPosition(col: 0, row: 0), currentLayout: .empty).updatedLayout!
        
        let output = sut.execute(widget: widget, currentLayout: layout)
        
        XCTAssertEqual(output.updatedLayout.usedCells, 0)
    }
    
    func test_removeNonExistentWidget_returnsSameLayout() {
        let layout = LayoutState.empty
        let widget = Widget(type: .location, size: .medium)
        
        let output = sut.execute(widget: widget, currentLayout: layout)
        
        XCTAssertEqual(output.updatedLayout.grid, layout.grid)
        XCTAssertEqual(output.updatedLayout.placedWidgets.count, 0)
    }
}
