//
//  LayoutWidgetsUseCase.swift
//  PhotoStoryWidgetGrid
//
//  Domain Layer: 依優先級重排 Widget（放置 / 溢出）
//

import Foundation

/// LayoutWidgetsUseCase 輸出
public struct LayoutWidgetsOutput: Equatable, Sendable {
    public let placedWidgets: [Widget]
    public let overflowWidgets: [Widget]
    public let layoutState: LayoutState
    
    public init(placedWidgets: [Widget], overflowWidgets: [Widget], layoutState: LayoutState) {
        self.placedWidgets = placedWidgets
        self.overflowWidgets = overflowWidgets
        self.layoutState = layoutState
    }
}

/// 依優先級重排 Widget；空間不足時按優先級決定保留/溢出
public struct LayoutWidgetsUseCase: Sendable {
    
    private let placeUseCase = PlaceWidgetUseCase()
    
    public init() {}
    
    /// - Parameter widgets: 所有 Widget（含 enabled 與 disabled）
    /// - Returns: LayoutWidgetsOutput(placedWidgets, overflowWidgets, layoutState)
    public func execute(widgets: [Widget]) -> LayoutWidgetsOutput {
        execute(widgets: widgets, preserveLayout: nil)
    }

    /// - Parameters:
    ///   - widgets: 所有 Widget（含 enabled 與 disabled）
    ///   - preserveLayout: 若提供，則盡量保留既有 widget 位置，僅放置新 widget
    /// - Returns: LayoutWidgetsOutput(placedWidgets, overflowWidgets, layoutState)
    public func execute(widgets: [Widget], preserveLayout: LayoutState?) -> LayoutWidgetsOutput {
        let enabled = widgets.filter { $0.enabled }
        let withPriority = enabled.enumerated().map { index, w in
            var widget = w
            widget.addOrder = index
            widget.priority = widget.calculatePriority(addOrder: index)
            return widget
        }
        let sorted = sortByPriority(withPriority)

        var currentLayout: LayoutState
        var placed: [Widget] = []

        if let base = preserveLayout {
            let existingById = Dictionary(uniqueKeysWithValues: base.placedWidgets.map { ($0.id, $0) })
            let removedIds = Set(existingById.keys).subtracting(enabled.map(\.id))
            let sizeChangedIds = Set(existingById.keys.filter { id in
                guard let existing = existingById[id], let updated = sorted.first(where: { $0.id == id }) else { return false }
                return existing.size != updated.size
            })
            let mustReplaceIds = removedIds.union(sizeChangedIds)
            let newOrReplacedWidgets = sorted.filter { mustReplaceIds.contains($0.id) || !existingById.keys.contains($0.id) }

            var grid = base.grid
            var placedWidgets = base.placedWidgets

            for w in placedWidgets where mustReplaceIds.contains(w.id) {
                if let pos = w.position {
                    clearGrid(&grid, widgetId: w.id, size: w.size, at: pos)
                }
            }
            placedWidgets = placedWidgets.filter { !mustReplaceIds.contains($0.id) }

            let keptWidgets = placedWidgets.map { existing -> Widget in
                guard let updated = sorted.first(where: { $0.id == existing.id }) else { return existing }
                var merged = updated
                merged.position = existing.position
                return merged
            }
            placed = keptWidgets
            currentLayout = LayoutState(
                grid: grid,
                placedWidgets: keptWidgets,
                overflowWidgets: [],
                usedCells: countUsedCells(grid)
            )

            for widget in newOrReplacedWidgets {
                if let position = findAvailablePosition(for: widget.size, in: currentLayout) {
                    let output = placeUseCase.execute(widget: widget, position: position, currentLayout: currentLayout)
                    if let newLayout = output.updatedLayout {
                        currentLayout = newLayout
                        if let updated = newLayout.placedWidgets.first(where: { $0.id == widget.id }) {
                            placed.append(updated)
                        } else {
                            placed.append(widget)
                        }
                    }
                }
            }
        } else {
            currentLayout = LayoutState.empty
            for widget in sorted {
                if let position = findAvailablePosition(for: widget.size, in: currentLayout) {
                    let output = placeUseCase.execute(widget: widget, position: position, currentLayout: currentLayout)
                    if let newLayout = output.updatedLayout {
                        currentLayout = newLayout
                        if let updated = newLayout.placedWidgets.first(where: { $0.id == widget.id }) {
                            placed.append(updated)
                        } else {
                            placed.append(widget)
                        }
                    } else {
                        placed.append(widget)
                    }
                }
            }
        }

        let placedIds = Set(placed.map(\.id))
        let overflow = sorted.filter { !placedIds.contains($0.id) }

        return LayoutWidgetsOutput(
            placedWidgets: placed,
            overflowWidgets: overflow,
            layoutState: currentLayout
        )
    }
    
    private func sortByPriority(_ widgets: [Widget]) -> [Widget] {
        widgets.sorted { ($0.priority ?? 0) > ($1.priority ?? 0) }
    }
    
    private func findAvailablePosition(for size: WidgetSize, in layout: LayoutState) -> GridPosition? {
        for row in 0..<LayoutState.rows {
            for col in 0..<LayoutState.columns {
                let position = GridPosition(col: col, row: row)
                guard position.canFit(size: size) else { continue }
                if layout.canPlace(at: position, size: size, excludingWidgetId: nil) {
                    return position
                }
            }
        }
        return nil
    }

    private func clearGrid(_ grid: inout [[String?]], widgetId: String, size: WidgetSize, at position: GridPosition) {
        for r in position.row..<(position.row + size.rows) {
            for c in position.col..<(position.col + size.columns) {
                if r < LayoutState.rows, c < LayoutState.columns, grid[r][c] == widgetId {
                    grid[r][c] = nil
                }
            }
        }
    }

    private func countUsedCells(_ grid: [[String?]]) -> Int {
        grid.flatMap { $0 }.filter { $0 != nil }.count
    }
}
