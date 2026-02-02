//
//  SwapWidgetUseCase.swift
//  PhotoStoryWidgetGrid
//
//  Domain Layer: Swap 邏輯
//
//  Swap 定義（當 A 比 B 小）：
//  - A widget：移動到 B widget 原本佔據的空間裡，若有多個選擇則取與 A 原位置最小距離者
//  - B widget：涵蓋原本 A widget 佔據的空間，及其他空格
//

import Foundation

/// SwapWidgetUseCase 輸出
public struct SwapWidgetOutput: Equatable, Sendable {
    public let swapped: Bool
    public let updatedLayout: LayoutState?
    
    public init(swapped: Bool, updatedLayout: LayoutState?) {
        self.swapped = swapped
        self.updatedLayout = updatedLayout
    }
}

/// Swap 邏輯：A(小) 進 B 空間、B(大) 涵蓋 A 空間
public struct SwapWidgetUseCase: Sendable {
    
    private let canPlaceUseCase = CanPlaceWidgetUseCase()
    
    public init() {}
    
    /// 檢查是否可 swap
    public func canSwap(
        dragging: Widget,
        dropPosition: GridPosition,
        currentLayout: LayoutState
    ) -> Bool {
        canTwoWidgetSwap(dragging: dragging, dropPosition: dropPosition, currentLayout: currentLayout)
    }
    
    /// 執行 swap
    public func execute(
        dragging: Widget,
        dropPosition: GridPosition,
        currentLayout: LayoutState
    ) -> SwapWidgetOutput {
        WidgetGridLogger.logSwapExecute(dragging: dragging, dropPosition: dropPosition)
        let twoWidgetResult = tryTwoWidgetSwap(dragging: dragging, dropPosition: dropPosition, currentLayout: currentLayout)
        if twoWidgetResult.swapped {
            WidgetGridLogger.logSwapResult(swapped: true, kind: "twoWidget")
        } else {
            WidgetGridLogger.logSwapResult(swapped: false, kind: "none")
        }
        return twoWidgetResult
    }
    
    // MARK: - Swap 邏輯

    private func canTwoWidgetSwap(
        dragging: Widget,
        dropPosition: GridPosition,
        currentLayout: LayoutState
    ) -> Bool {
        guard dragging.position != nil,
              let target = currentLayout.widget(overlappingPosition: dropPosition, size: dragging.size, excludingWidgetId: dragging.id),
              target.id != dragging.id,
              target.position != nil else {
            return false
        }
        return findBestTwoWidgetSwapPlacement(dragging: dragging, target: target, currentLayout: currentLayout) != nil
    }

    /// Swap 定義：A(小) 進 B 空間、B(大) 涵蓋 A 空間
    /// - A：移動到 B 原本空間內，多選時取與 A 原位置最小距離
    /// - B：涵蓋 A 原本空間
    /// - 若兩者同尺寸，則直接位置交換
    private func findBestTwoWidgetSwapPlacement(
        dragging: Widget,
        target: Widget,
        currentLayout: LayoutState
    ) -> (draggingPos: GridPosition, targetPos: GridPosition)? {
        guard let dragPos = dragging.position,
              let targetPos = target.position else { return nil }
        let excludeIds = Set([dragging.id, target.id])

        let dragCells = dragging.size.cellCount
        let targetCells = target.size.cellCount

        if dragCells == targetCells {
            // 同尺寸：直接位置交換
            if !overlaps(dragPos, size: dragging.size, with: targetPos, size: target.size),
               canPlaceUseCase.execute(widget: dragging, position: targetPos, currentLayout: currentLayout, excludingWidgetIds: excludeIds).canPlace,
               canPlaceUseCase.execute(widget: target, position: dragPos, currentLayout: currentLayout, excludingWidgetIds: excludeIds).canPlace {
                return (targetPos, dragPos)
            }
            return nil
        }

        // A = 較小者，B = 較大者
        let (aWidget, bWidget, aPos, bPos): (Widget, Widget, GridPosition, GridPosition) = dragCells < targetCells
            ? (dragging, target, dragPos, targetPos)
            : (target, dragging, targetPos, dragPos)

        // 枚舉 B 的可能位置（涵蓋 A 空間），對每個 B 找不重疊的 A 位置（在 B 原空間內、與 A 原位置最小距離）
        var bestPair: (aPlace: GridPosition, bPlace: GridPosition)?
        var bestADist = Int.max

        for bPlace in enumerateBPositions(
            b: bWidget,
            aSpaceTopLeft: aPos,
            aSpaceSize: aWidget.size,
            currentLayout: currentLayout,
            excludeIds: excludeIds
        ) {
            guard let aPlace = findBestAPosition(
                a: aWidget,
                aOriginalPos: aPos,
                bSpaceTopLeft: bPos,
                bSpaceSize: bWidget.size,
                excludeBPlace: bPlace,
                excludeBSize: bWidget.size,
                currentLayout: currentLayout,
                excludeIds: excludeIds
            ) else { continue }
            let d = manhattanDistance(from: aPos, to: aPlace)
            if d < bestADist {
                bestADist = d
                bestPair = (aPlace, bPlace)
            }
        }

        guard let (aPlace, bPlace) = bestPair else { return nil }

        if dragCells < targetCells {
            return (aPlace, bPlace)
        } else {
            return (bPlace, aPlace)
        }
    }

    /// A(小) 在 B 空間內的最佳位置：與 A 原位置最小距離，且不與 B 的新位置重疊
    private func findBestAPosition(
        a: Widget,
        aOriginalPos: GridPosition,
        bSpaceTopLeft: GridPosition,
        bSpaceSize: WidgetSize,
        excludeBPlace: GridPosition,
        excludeBSize: WidgetSize,
        currentLayout: LayoutState,
        excludeIds: Set<String>
    ) -> GridPosition? {
        let maxCol = bSpaceTopLeft.col + bSpaceSize.columns - a.size.columns
        let maxRow = bSpaceTopLeft.row + bSpaceSize.rows - a.size.rows
        guard maxCol >= bSpaceTopLeft.col, maxRow >= bSpaceTopLeft.row else { return nil }

        var best: GridPosition?
        var bestDist = Int.max
        for r in bSpaceTopLeft.row...maxRow {
            for c in bSpaceTopLeft.col...maxCol {
                let pos = GridPosition(col: c, row: r)
                guard !overlaps(pos, size: a.size, with: excludeBPlace, size: excludeBSize),
                      canPlaceUseCase.execute(widget: a, position: pos, currentLayout: currentLayout, excludingWidgetIds: excludeIds).canPlace else { continue }
                let d = manhattanDistance(from: aOriginalPos, to: pos)
                if d < bestDist {
                    bestDist = d
                    best = pos
                }
            }
        }
        return best
    }

    /// B(大) 涵蓋 A 空間的所有可能位置
    private func enumerateBPositions(
        b: Widget,
        aSpaceTopLeft: GridPosition,
        aSpaceSize: WidgetSize,
        currentLayout: LayoutState,
        excludeIds: Set<String>
    ) -> [GridPosition] {
        // B 必須能涵蓋 A：若 B 較窄或較矮則無法覆蓋，直接回傳空
        guard b.size.columns >= aSpaceSize.columns, b.size.rows >= aSpaceSize.rows else {
            return []
        }
        let minCol = max(0, aSpaceTopLeft.col + aSpaceSize.columns - b.size.columns)
        let maxCol = aSpaceTopLeft.col
        let minRow = max(0, aSpaceTopLeft.row + aSpaceSize.rows - b.size.rows)
        let maxRow = aSpaceTopLeft.row
        guard minCol <= maxCol, minRow <= maxRow else { return [] }

        var result: [GridPosition] = []
        for r in minRow...maxRow {
            for c in minCol...maxCol {
                let pos = GridPosition(col: c, row: r)
                if pos.canFit(size: b.size),
                   canPlaceUseCase.execute(widget: b, position: pos, currentLayout: currentLayout, excludingWidgetIds: excludeIds).canPlace {
                    result.append(pos)
                }
            }
        }
        return result
    }

    private func manhattanDistance(from a: GridPosition, to b: GridPosition) -> Int {
        abs(a.col - b.col) + abs(a.row - b.row)
    }

    private func tryTwoWidgetSwap(
        dragging: Widget,
        dropPosition: GridPosition,
        currentLayout: LayoutState
    ) -> SwapWidgetOutput {
        guard dragging.position != nil else {
            return SwapWidgetOutput(swapped: false, updatedLayout: nil)
        }
        guard let target = currentLayout.widget(overlappingPosition: dropPosition, size: dragging.size, excludingWidgetId: dragging.id),
              target.id != dragging.id,
              target.position != nil,
              let (draggingPlacePos, targetPlacePos) = findBestTwoWidgetSwapPlacement(dragging: dragging, target: target, currentLayout: currentLayout) else {
            return SwapWidgetOutput(swapped: false, updatedLayout: nil)
        }
        
        WidgetGridLogger.logSwapTwoWidget(
            dragging: dragging,
            target: target,
            draggingPlacePos: draggingPlacePos,
            targetPlacePos: targetPlacePos
        )
        var placedWidgets = currentLayout.placedWidgets
        placedWidgets.removeAll { $0.id == dragging.id || $0.id == target.id }

        var updatedDragging = dragging
        updatedDragging.position = draggingPlacePos
        var updatedTarget = target
        updatedTarget.position = targetPlacePos
        placedWidgets.append(contentsOf: [updatedDragging, updatedTarget])

        let grid = buildGrid(from: placedWidgets)
        return SwapWidgetOutput(swapped: true, updatedLayout: LayoutState(
            grid: grid,
            placedWidgets: placedWidgets,
            overflowWidgets: currentLayout.overflowWidgets,
            usedCells: countUsedCells(grid)
        ))
    }
    
    private func overlaps(_ pos1: GridPosition, size s1: WidgetSize, with pos2: GridPosition, size s2: WidgetSize) -> Bool {
        pos1.col < pos2.col + s2.columns
            && pos2.col < pos1.col + s1.columns
            && pos1.row < pos2.row + s2.rows
            && pos2.row < pos1.row + s1.rows
    }
    
    // MARK: - Helpers

    /// 從 placedWidgets 重建 grid，確保 grid 與 placedWidgets 一致（避免第二次 swap 時位置不同步）
    private func buildGrid(from placedWidgets: [Widget]) -> [[String?]] {
        var grid = Array(repeating: Array(repeating: nil as String?, count: LayoutState.columns), count: LayoutState.rows)
        for widget in placedWidgets {
            guard let pos = widget.position else { continue }
            fillGrid(&grid, widgetId: widget.id, size: widget.size, at: pos)
        }
        return grid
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
    
    private func countUsedCells(_ grid: [[String?]]) -> Int {
        grid.flatMap { $0 }.filter { $0 != nil }.count
    }
}
