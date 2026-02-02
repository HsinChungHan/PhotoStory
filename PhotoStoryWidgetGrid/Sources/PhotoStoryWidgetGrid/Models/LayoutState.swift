//
//  LayoutState.swift
//  PhotoStoryWidgetGrid
//
//  Domain Model: 佈局狀態快照
//

import Foundation

public struct LayoutState: Equatable, Sendable {
    /// grid[row][col] = widgetId 或 nil
    public var grid: [[String?]]
    public var placedWidgets: [Widget]
    public var overflowWidgets: [Widget]
    public var usedCells: Int
    
    public static let rows = 15
    public static let columns = 15
    public static var totalCells: Int { rows * columns }
    
    public init(
        grid: [[String?]],
        placedWidgets: [Widget],
        overflowWidgets: [Widget],
        usedCells: Int
    ) {
        self.grid = grid
        self.placedWidgets = placedWidgets
        self.overflowWidgets = overflowWidgets
        self.usedCells = usedCells
    }
    
    public static var empty: LayoutState {
        LayoutState(
            grid: Array(repeating: Array(repeating: nil as String?, count: columns), count: rows),
            placedWidgets: [],
            overflowWidgets: [],
            usedCells: 0
        )
    }
    
    /// 是否可在指定位置放置指定尺寸（邊界 + 碰撞；excludingWidgetId 視為空格）
    public func canPlace(at position: GridPosition, size: WidgetSize, excludingWidgetId: String? = nil) -> Bool {
        let excluded = excludingWidgetId.map { Set([$0]) } ?? []
        return canPlace(at: position, size: size, excludingWidgetIds: excluded)
    }
    
    /// 是否可在指定位置放置指定尺寸（可排除多個 widget，用於 swap 時雙方皆須移動）
    public func canPlace(at position: GridPosition, size: WidgetSize, excludingWidgetIds: Set<String>) -> Bool {
        guard position.canFit(size: size) else { return false }
        for r in position.row..<(position.row + size.rows) {
            for c in position.col..<(position.col + size.columns) {
                guard r < Self.rows, c < Self.columns else { return false }
                let cell = grid[r][c]
                if let id = cell, !excludingWidgetIds.contains(id) { return false }
            }
        }
        return true
    }
    
    /// 取得佔用指定格子的 Widget（若該格被佔用）
    public func widget(occupyingCol col: Int, row: Int) -> Widget? {
        widget(occupyingCol: col, row: row, excludingWidgetId: nil)
    }

    /// 取得佔用指定格子的 Widget（可排除指定 widget，用於拖曳時偵測「碰觸到其他 widget」）
    /// - 拖曳 story 2x2 時，若未排除，可能因 story 在列表中較前而誤判
    public func widget(occupyingCol col: Int, row: Int, excludingWidgetId: String?) -> Widget? {
        placedWidgets.first { w in
            if let exclude = excludingWidgetId, w.id == exclude { return false }
            guard let pos = w.position else { return false }
            return col >= pos.col && col < pos.col + w.size.columns
                && row >= pos.row && row < pos.row + w.size.rows
        }
    }

    /// 取得與指定矩形重疊的 Widget（用於拖曳大 widget 時偵測碰觸與 swap 目標）
    /// - 檢查 footprint 內每一格，回傳第一個佔用任一格的 widget（排除 excludingWidgetId）
    /// - effectiveScale: 有效判斷範圍縮放（預設 0.85）。僅檢查中心 85% 區域，提升落點精確性
    public func widget(overlappingPosition position: GridPosition, size: WidgetSize, excludingWidgetId: String?, effectiveScale: Double = 0.85) -> Widget? {
        let effCols = max(1, Int(Double(size.columns) * effectiveScale))
        let effRows = max(1, Int(Double(size.rows) * effectiveScale))
        let offsetCol = (size.columns - effCols) / 2
        let offsetRow = (size.rows - effRows) / 2
        let startCol = position.col + offsetCol
        let startRow = position.row + offsetRow
        for r in startRow..<(startRow + effRows) {
            for c in startCol..<(startCol + effCols) {
                guard r >= 0, r < Self.rows, c >= 0, c < Self.columns else { continue }
                if let w = widget(occupyingCol: c, row: r, excludingWidgetId: excludingWidgetId) {
                    return w
                }
            }
        }
        return nil
    }
}
