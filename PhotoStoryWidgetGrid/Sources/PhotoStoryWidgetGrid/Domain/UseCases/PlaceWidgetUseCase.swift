//
//  PlaceWidgetUseCase.swift
//  PhotoStoryWidgetGrid
//
//  Domain Layer: 放置 Widget 到指定位置
//

import Foundation

/// PlaceWidgetUseCase 輸出
public struct PlaceWidgetOutput: Equatable, Sendable {
    public let placed: Bool
    public let updatedLayout: LayoutState?
    
    public init(placed: Bool, updatedLayout: LayoutState?) {
        self.placed = placed
        self.updatedLayout = updatedLayout
    }
}

/// 放置 Widget 到指定 GridPosition（碰撞檢測、更新網格）
public struct PlaceWidgetUseCase: Sendable {
    
    public init() {}
    
    /// - Parameters:
    ///   - widget: 要放置的 Widget
    ///   - position: 目標位置
    ///   - currentLayout: 當前佈局狀態
    /// - Returns: PlaceWidgetOutput(placed: Bool, updatedLayout: LayoutState?)
    public func execute(
        widget: Widget,
        position: GridPosition,
        currentLayout: LayoutState
    ) -> PlaceWidgetOutput {
        let canPlaceUseCase = CanPlaceWidgetUseCase()
        let canPlace = canPlaceUseCase.execute(
            widget: widget,
            position: position,
            currentLayout: currentLayout,
            excludingWidgetId: widget.id  // 移動同一 widget 時排除其原位置
        ).canPlace
        guard canPlace else {
            return PlaceWidgetOutput(placed: false, updatedLayout: nil)
        }
        
        var grid = currentLayout.grid
        var placedWidgets = currentLayout.placedWidgets
        
        // 若 Widget 已在列表中，先清除其舊位置
        if let existingIndex = placedWidgets.firstIndex(where: { $0.id == widget.id }) {
            let existing = placedWidgets[existingIndex]
            if let oldPos = existing.position {
                clearGrid(&grid, widgetId: existing.id, size: existing.size, at: oldPos)
            }
            placedWidgets.remove(at: existingIndex)
        }
        
        // 填充新位置
        fillGrid(&grid, widgetId: widget.id, size: widget.size, at: position)
        
        var updatedWidget = widget
        updatedWidget.position = position
        updatedWidget.enabled = true
        placedWidgets.append(updatedWidget)
        
        let usedCells = countUsedCells(grid)
        let newLayout = LayoutState(
            grid: grid,
            placedWidgets: placedWidgets,
            overflowWidgets: currentLayout.overflowWidgets,
            usedCells: usedCells
        )
        return PlaceWidgetOutput(placed: true, updatedLayout: newLayout)
    }
    
    private func fillGrid(_ grid: inout [[String?]], widgetId: String, size: WidgetSize, at position: GridPosition) {
        for r in position.row..<(position.row + size.rows) {
            for c in position.col..<(position.col + size.columns) {
                if r < LayoutState.rows && c < LayoutState.columns {
                    grid[r][c] = widgetId
                }
            }
        }
    }
    
    private func clearGrid(_ grid: inout [[String?]], widgetId: String, size: WidgetSize, at position: GridPosition) {
        for r in position.row..<(position.row + size.rows) {
            for c in position.col..<(position.col + size.columns) {
                if r < LayoutState.rows && c < LayoutState.columns && grid[r][c] == widgetId {
                    grid[r][c] = nil
                }
            }
        }
    }
    
    private func countUsedCells(_ grid: [[String?]]) -> Int {
        grid.flatMap { $0 }.filter { $0 != nil }.count
    }
}
