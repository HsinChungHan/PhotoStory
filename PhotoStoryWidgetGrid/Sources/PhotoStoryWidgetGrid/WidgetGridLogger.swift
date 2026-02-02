//
//  WidgetGridLogger.swift
//  PhotoStoryWidgetGrid
//
//  位移除錯用 Logger（os.log）
//

import Foundation
import os
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Widget Grid 位移除錯專用 Logger
enum WidgetGridLogger {
    private static let logger = Logger(
        subsystem: "com.photostory.widgetgrid",
        category: "swap"
    )

    /// 記錄 widget 簡短描述（type + size）
    static func widgetDesc(_ w: Widget) -> String {
        "\(w.type.rawValue) \(w.size.rawValue)"
    }

    /// 記錄 GridPosition
    static func posDesc(_ p: GridPosition) -> String {
        "(col:\(p.col), row:\(p.row))"
    }

    // MARK: - 拖曳碰到其他 widget

    /// 記錄拖曳中的 widget 碰到的 widget 資訊
    static func logDragTouching(dragging: Widget, touched: Widget, position: GridPosition) {
        let touchedPos = touched.position.map { Self.posDesc($0) } ?? "?"
        logger.debug("[WidgetGrid][dragTouching] dragging=\(Self.widgetDesc(dragging)) 碰到 touched=\(Self.widgetDesc(touched))@\(touchedPos) drop格子=\(Self.posDesc(position))")
    }

    // MARK: - 拖曳開始

    static func logDragStarted(widget: Widget) {
        guard let pos = widget.position else { return }
        logger.debug("[WidgetGrid][dragStarted] widget=\(Self.widgetDesc(widget)) 起始位置=\(Self.posDesc(pos))")
    }

    // MARK: - 手指放開

    static func logDragEnded(
        widget: Widget,
        fingerLocation: CGPoint,
        dropPosition: GridPosition,
        isValidPosition: Bool
    ) {
        logger.debug("[WidgetGrid][dragEnded] widget=\(Self.widgetDesc(widget)) 手指位置=(\(fingerLocation.x),\(fingerLocation.y)) drop格子=\(Self.posDesc(dropPosition)) isValid=\(isValidPosition)")
    }

    // MARK: - Swap 執行

    static func logSwapExecute(
        dragging: Widget,
        dropPosition: GridPosition
    ) {
        guard let oldPos = dragging.position else { return }
        logger.debug("[WidgetGrid][swapExecute] dragging=\(Self.widgetDesc(dragging)) 起始=\(Self.posDesc(oldPos)) drop=\(Self.posDesc(dropPosition))")
    }

    static func logSwapTwoWidget(
        dragging: Widget,
        target: Widget,
        draggingPlacePos: GridPosition,
        targetPlacePos: GridPosition
    ) {
        logger.debug("[WidgetGrid][swapTwoWidget] dragging=\(Self.widgetDesc(dragging))→\(Self.posDesc(draggingPlacePos)) target=\(Self.widgetDesc(target))→\(Self.posDesc(targetPlacePos))")
    }

    static func logSwapResult(swapped: Bool, kind: String) {
        logger.debug("[WidgetGrid][swapResult] \(kind) swapped=\(swapped)")
    }

    /// 一般放置（非 swap）
    static func logPlace(widget: Widget, position: GridPosition) {
        logger.debug("[WidgetGrid][place] widget=\(Self.widgetDesc(widget)) 放置到=\(Self.posDesc(position))")
    }
}
