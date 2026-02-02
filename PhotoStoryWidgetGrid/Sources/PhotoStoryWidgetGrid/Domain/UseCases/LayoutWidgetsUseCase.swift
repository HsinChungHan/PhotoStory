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
        let enabled = widgets.filter { $0.enabled }
        let withPriority = enabled.enumerated().map { index, w in
            var widget = w
            widget.addOrder = index
            widget.priority = widget.calculatePriority(addOrder: index)
            return widget
        }
        let sorted = sortByPriority(withPriority)
        
        var currentLayout = LayoutState.empty
        var placed: [Widget] = []
        var overflow: [Widget] = []
        
        for widget in sorted {
            if let position = findAvailablePosition(for: widget.size, in: currentLayout) {
                let output = placeUseCase.execute(widget: widget, position: position, currentLayout: currentLayout)
                if let newLayout = output.updatedLayout {
                    currentLayout = newLayout
                    // 使用已帶 position 的 widget（來自 PlaceWidgetUseCase 回傳的 layout）
                    if let updated = newLayout.placedWidgets.first(where: { $0.id == widget.id }) {
                        placed.append(updated)
                    } else {
                        placed.append(widget)
                    }
                } else {
                    overflow.append(widget)
                }
            } else {
                overflow.append(widget)
            }
        }
        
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
}
