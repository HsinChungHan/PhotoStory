//
//  WidgetGridFeatureTests.swift
//  PhotoStoryWidgetGridTests
//
//  TDD: WidgetGridFeature (TCA Reducer)
//

import XCTest
@testable import PhotoStoryWidgetGrid
import ComposableArchitecture

@MainActor
final class WidgetGridFeatureTests: XCTestCase {
    
    func test_initialState() async {
        let store = TestStore(initialState: WidgetGridFeature.State()) { WidgetGridFeature() }
        store.assert {
            $0.widgets = []
            $0.dragState.isDragging = false
            $0.dragState.showGrid = false
            $0.layoutState.usedCells = 0
        }
    }
    
    func test_layoutChanged_updatesState() async {
        let store = TestStore(initialState: WidgetGridFeature.State()) { WidgetGridFeature() }
        let widget = Widget(type: .location, size: .medium)
        let layoutUseCase = LayoutWidgetsUseCase()
        let output = layoutUseCase.execute(widgets: [widget])
        await store.send(.layoutChanged([widget])) {
            $0.widgets = output.placedWidgets + output.overflowWidgets
            $0.layoutState = output.layoutState
        }
    }
    
    func test_placeWidget_updatesState() async {
        let store = TestStore(initialState: WidgetGridFeature.State()) { WidgetGridFeature() }
        let widget = Widget(type: .location, size: .medium)
        let position = GridPosition(col: 0, row: 0)
        var expectedWidget = widget
        expectedWidget.position = position
        expectedWidget.enabled = true
        var expectedGrid = Array(repeating: Array(repeating: nil as String?, count: LayoutState.columns), count: LayoutState.rows)
        expectedGrid[0][0] = widget.id
        expectedGrid[0][1] = widget.id
        await store.send(.placeWidget(widget, position)) {
            $0.widgets = [expectedWidget]
            $0.layoutState = LayoutState(
                grid: expectedGrid,
                placedWidgets: [expectedWidget],
                overflowWidgets: [],
                usedCells: 2
            )
        }
    }
    
    func test_dragStarted_updatesDragState() async {
        let store = TestStore(initialState: WidgetGridFeature.State()) { WidgetGridFeature() }
        let widget = Widget(type: .location, size: .medium)
        
        await store.send(.dragStarted(widget)) {
            $0.dragState.isDragging = true
            $0.dragState.draggingWidget = widget
            $0.dragState.showGrid = true
        }
    }
    
    func test_dragMoved_updatesPreviewPosition() async {
        let widget = Widget(type: .location, size: .medium)
        let initialState = WidgetGridFeature.State(
            dragState: DragState(
                isDragging: true,
                draggingWidget: widget,
                showGrid: true
            )
        )
        let store = TestStore(initialState: initialState) { WidgetGridFeature() }
        let position = GridPosition(col: 1, row: 0)
        
        await store.send(.dragMoved(position)) {
            $0.dragState.previewPosition = position
            $0.dragState.isValidPosition = true // 空佈局下 (1,0) 可放置 medium
        }
    }
    
    func test_dragEnded_whenValid_clearsDragStateAndUpdatesLayout() async {
        var widget = Widget(type: .location, size: .medium)
        widget.position = GridPosition(col: 0, row: 0)
        var grid = Array(repeating: Array(repeating: nil as String?, count: LayoutState.columns), count: LayoutState.rows)
        grid[0][0] = widget.id
        grid[0][1] = widget.id
        let layout = LayoutState(
            grid: grid,
            placedWidgets: [widget],
            overflowWidgets: [],
            usedCells: 2
        )
        let initialState = WidgetGridFeature.State(
            widgets: [widget],
            dragState: DragState(
                isDragging: true,
                draggingWidget: widget,
                previewPosition: GridPosition(col: 1, row: 0),
                isValidPosition: true,
                showGrid: true
            ),
            layoutState: layout
        )
        let store = TestStore(initialState: initialState) { WidgetGridFeature() }
        var expectedWidget = widget
        expectedWidget.position = GridPosition(col: 1, row: 0)
        var expectedGrid = Array(repeating: Array(repeating: nil as String?, count: LayoutState.columns), count: LayoutState.rows)
        expectedGrid[0][1] = widget.id
        expectedGrid[0][2] = widget.id
        await store.send(.dragEnded(GridPosition(col: 1, row: 0))) {
            $0.dragState = .initial
            $0.widgets = [expectedWidget]
            $0.layoutState = LayoutState(
                grid: expectedGrid,
                placedWidgets: [expectedWidget],
                overflowWidgets: [],
                usedCells: 2
            )
        }
    }
    
    func test_removeWidget_clearsFromLayout() async {
        var widget = Widget(type: .location, size: .medium)
        widget.position = GridPosition(col: 0, row: 0)
        let placeUseCase = PlaceWidgetUseCase()
        let output = placeUseCase.execute(widget: widget, position: GridPosition(col: 0, row: 0), currentLayout: .empty)
        guard let newLayout = output.updatedLayout else {
            XCTFail("place should succeed")
            return
        }
        let initialState = WidgetGridFeature.State(
            widgets: newLayout.placedWidgets + newLayout.overflowWidgets,
            layoutState: newLayout
        )
        let store = TestStore(initialState: initialState) { WidgetGridFeature() }
        await store.send(.removeWidget(widget)) {
            $0.widgets = []
            $0.layoutState = LayoutState(
                grid: Array(repeating: Array(repeating: nil, count: LayoutState.columns), count: LayoutState.rows),
                placedWidgets: [],
                overflowWidgets: [],
                usedCells: 0
            )
        }
    }
}
