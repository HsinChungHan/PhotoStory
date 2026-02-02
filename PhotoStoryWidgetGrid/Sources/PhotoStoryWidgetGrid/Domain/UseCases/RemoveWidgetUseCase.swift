//
//  RemoveWidgetUseCase.swift
//  PhotoStoryWidgetGrid
//
//  Domain Layer: 從佈局中移除 Widget
//

import Foundation

/// RemoveWidgetUseCase 輸出
public struct RemoveWidgetOutput: Equatable, Sendable {
    public let updatedLayout: LayoutState
    
    public init(updatedLayout: LayoutState) {
        self.updatedLayout = updatedLayout
    }
}

/// 從佈局中移除指定 Widget、釋放格子
public struct RemoveWidgetUseCase: Sendable {
    
    public init() {}
    
    /// - Parameters:
    ///   - widget: 要移除的 Widget
    ///   - currentLayout: 當前佈局狀態
    /// - Returns: RemoveWidgetOutput(updatedLayout: LayoutState)
    public func execute(widget: Widget, currentLayout: LayoutState) -> RemoveWidgetOutput {
        var grid = currentLayout.grid
        var placedWidgets = currentLayout.placedWidgets
        
        guard let index = placedWidgets.firstIndex(where: { $0.id == widget.id }) else {
            return RemoveWidgetOutput(updatedLayout: currentLayout)
        }
        
        let existing = placedWidgets[index]
        if let position = existing.position {
            clearGrid(&grid, widgetId: existing.id, size: existing.size, at: position)
        }
        placedWidgets.remove(at: index)
        
        let usedCells = countUsedCells(grid)
        let newLayout = LayoutState(
            grid: grid,
            placedWidgets: placedWidgets,
            overflowWidgets: currentLayout.overflowWidgets,
            usedCells: usedCells
        )
        return RemoveWidgetOutput(updatedLayout: newLayout)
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
