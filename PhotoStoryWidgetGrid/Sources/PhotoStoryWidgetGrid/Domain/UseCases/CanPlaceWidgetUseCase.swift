//
//  CanPlaceWidgetUseCase.swift
//  PhotoStoryWidgetGrid
//
//  Domain Layer: 檢查是否可在指定位置放置 Widget
//

import Foundation

/// CanPlaceWidgetUseCase 輸出
public struct CanPlaceWidgetOutput: Equatable, Sendable {
    public let canPlace: Bool
    
    public init(canPlace: Bool) {
        self.canPlace = canPlace
    }
}

/// 檢查是否可以在指定位置放置 Widget（邊界、碰撞）
public struct CanPlaceWidgetUseCase: Sendable {
    
    public init() {}
    
    /// - Parameters:
    ///   - widget: 要放置的 Widget
    ///   - position: 目標位置
    ///   - currentLayout: 當前佈局狀態
    ///   - excludingWidgetId: 視為空格的 Widget ID（用於互換判斷）
    /// - Returns: CanPlaceWidgetOutput(canPlace: Bool)
    public func execute(
        widget: Widget,
        position: GridPosition,
        currentLayout: LayoutState,
        excludingWidgetId: String? = nil
    ) -> CanPlaceWidgetOutput {
        let canPlace = currentLayout.canPlace(at: position, size: widget.size, excludingWidgetId: excludingWidgetId)
        return CanPlaceWidgetOutput(canPlace: canPlace)
    }
    
    /// 可排除多個 widget ID（用於 swap 時目標與拖曳雙方皆須移動）
    public func execute(
        widget: Widget,
        position: GridPosition,
        currentLayout: LayoutState,
        excludingWidgetIds: Set<String>
    ) -> CanPlaceWidgetOutput {
        let canPlace = currentLayout.canPlace(at: position, size: widget.size, excludingWidgetIds: excludingWidgetIds)
        return CanPlaceWidgetOutput(canPlace: canPlace)
    }
}
