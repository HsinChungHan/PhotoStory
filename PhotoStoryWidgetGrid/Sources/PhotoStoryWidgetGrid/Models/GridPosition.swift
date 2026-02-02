//
//  GridPosition.swift
//  PhotoStoryWidgetGrid
//
//  Domain Model: 網格位置 (col, row)
//

import Foundation

public struct GridPosition: Equatable, Sendable {
    public var col: Int
    public var row: Int
    
    public init(col: Int, row: Int) {
        self.col = col
        self.row = row
    }
    
    /// 網格常數（與 LayoutState 一致）
    private static var gridColumns: Int { LayoutState.columns }
    private static var gridRows: Int { LayoutState.rows }

    /// 該位置是否能容納指定尺寸（不超出網格邊界）
    public func canFit(size: WidgetSize) -> Bool {
        return col >= 0 && row >= 0
            && (col + size.columns) <= Self.gridColumns
            && (row + size.rows) <= Self.gridRows
    }
}
