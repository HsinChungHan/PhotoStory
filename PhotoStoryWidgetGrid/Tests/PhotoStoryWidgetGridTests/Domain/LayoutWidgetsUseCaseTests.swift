//
//  LayoutWidgetsUseCaseTests.swift
//  PhotoStoryWidgetGridTests
//
//  TDD: Domain Layer - LayoutWidgetsUseCase
//

import XCTest
@testable import PhotoStoryWidgetGrid

final class LayoutWidgetsUseCaseTests: XCTestCase {
    
    var sut: LayoutWidgetsUseCase!
    
    override func setUp() {
        super.setUp()
        sut = LayoutWidgetsUseCase()
    }
    
    override func tearDown() {
        sut = nil
        super.tearDown()
    }
    
    func test_emptyWidgets_returnsEmptyLayout() {
        let output = sut.execute(widgets: [])
        
        XCTAssertTrue(output.placedWidgets.isEmpty)
        XCTAssertTrue(output.overflowWidgets.isEmpty)
        XCTAssertEqual(output.layoutState.usedCells, 0)
    }
    
    func test_singleWidget_placesCorrectly() {
        let widget = Widget(type: .location, size: .medium)
        let output = sut.execute(widgets: [widget])
        
        XCTAssertEqual(output.placedWidgets.count, 1)
        XCTAssertTrue(output.overflowWidgets.isEmpty)
        XCTAssertEqual(output.layoutState.usedCells, 2)
        XCTAssertNotNil(output.placedWidgets[0].position)
    }
    
    func test_priority_storyPlacedFirst() {
        let story = Widget(type: .story, size: .large)
        let location = Widget(type: .location, size: .medium)
        let output = sut.execute(widgets: [location, story])
        
        XCTAssertEqual(output.placedWidgets.count, 2)
        XCTAssertEqual(output.placedWidgets[0].type, .story)
        XCTAssertEqual(output.placedWidgets[1].type, .location)
    }
    
    func test_overflow_whenFull() {
        // 15×15=225 格，60 個 L(2x2)=240 格會溢出
        let widgets: [Widget] = (0..<60).map { _ in Widget(type: .story, size: .large) }
        let output = sut.execute(widgets: widgets)
        
        XCTAssertGreaterThan(output.overflowWidgets.count, 0)
        XCTAssertEqual(output.placedWidgets.count + output.overflowWidgets.count, 60)
    }
    
    func test_disabledWidget_notPlaced() {
        var widget = Widget(type: .location, size: .medium)
        widget.enabled = false
        let output = sut.execute(widgets: [widget])
        
        XCTAssertTrue(output.placedWidgets.isEmpty)
        XCTAssertTrue(output.overflowWidgets.isEmpty)
    }
}
