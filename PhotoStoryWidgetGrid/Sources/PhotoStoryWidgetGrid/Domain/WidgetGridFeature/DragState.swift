//
//  DragState.swift
//  PhotoStoryWidgetGrid
//
//  TCA Feature：拖動中狀態（01_feature_state_action.md）
//

import Foundation

#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// 拖動中狀態（巢狀於 WidgetGridFeature.State）
public struct DragState: Equatable, Sendable {
    public var isDragging: Bool
    public var draggingWidget: Widget?
    /// 拖動位置（供 View 渲染預覽）；使用 (x, y) 以符合 Equatable
    public var dragLocationX: CGFloat
    public var dragLocationY: CGFloat
    public var previewPosition: GridPosition?
    public var isValidPosition: Bool
    public var showGrid: Bool
    /// 上次碰到的 widget ID（用於避免重複 log）
    public var lastTouchedWidgetId: String?
    
    public init(
        isDragging: Bool = false,
        draggingWidget: Widget? = nil,
        dragLocationX: CGFloat = 0,
        dragLocationY: CGFloat = 0,
        previewPosition: GridPosition? = nil,
        isValidPosition: Bool = false,
        showGrid: Bool = false,
        lastTouchedWidgetId: String? = nil
    ) {
        self.isDragging = isDragging
        self.draggingWidget = draggingWidget
        self.dragLocationX = dragLocationX
        self.dragLocationY = dragLocationY
        self.previewPosition = previewPosition
        self.isValidPosition = isValidPosition
        self.showGrid = showGrid
        self.lastTouchedWidgetId = lastTouchedWidgetId
    }
    
    public static let initial = DragState()
    
#if canImport(CoreGraphics)
    public var dragLocation: CGPoint {
        get { CGPoint(x: dragLocationX, y: dragLocationY) }
        set {
            dragLocationX = newValue.x
            dragLocationY = newValue.y
        }
    }
#endif
}
