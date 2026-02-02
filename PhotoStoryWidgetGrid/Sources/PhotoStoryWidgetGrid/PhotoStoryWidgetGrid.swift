//
//  PhotoStoryWidgetGrid.swift
//  PhotoStoryWidgetGrid
//
//  Package 公開入口
//

import SwiftUI

// MARK: - Public API Exports

// Models
public typealias PSWidget = Widget
public typealias PSWidgetSize = WidgetSize
public typealias PSWidgetType = WidgetType
public typealias PSWidgetConfig = WidgetConfig
public typealias PSWidgetStyle = WidgetStyle
public typealias PSGridPosition = GridPosition
public typealias PSLayoutState = LayoutState

// Views（TCA 版主入口）
public typealias WidgetGridView = WidgetGridFeatureView
public typealias PSWidgetGridView = WidgetGridFeatureView
public typealias PSWidgetGridFeatureView = WidgetGridFeatureView
public typealias PSSpaceStatusView = SpaceStatusView

// Feature (TCA)
public typealias PSWidgetGridFeature = WidgetGridFeature
public typealias PSDragState = DragState

// MARK: - Package Information

/// Widget Grid System 版本資訊
public struct WidgetGridInfo {
    /// 版本號
    public static let version = "1.0.0"
    
    /// 最低 iOS 版本
    public static let minimumiOSVersion = "15.0"
    
    /// 最低 macOS 版本
    public static let minimumMacOSVersion = "12.0"
    
    /// Package 名稱
    public static let packageName = "PhotoStoryWidgetGrid"
}

// MARK: - Widget Grid Protocol

/// Widget Grid 代理協議
public protocol WidgetGridDelegate: AnyObject {
    /// Widget 被點擊
    func widgetGrid(_ gridView: WidgetGridView, didTap widget: Widget)
    
    /// 佈局發生變化
    func widgetGrid(_ gridView: WidgetGridView, didChangeLayout widgets: [Widget])
    
    /// 無法添加 Widget（空間不足）
    func widgetGrid(_ gridView: WidgetGridView, cannotAdd widgetType: WidgetType, reason: String)
}

// MARK: - Default Implementation

public extension WidgetGridDelegate {
    func widgetGrid(_ gridView: WidgetGridView, didTap widget: Widget) {}
    func widgetGrid(_ gridView: WidgetGridView, didChangeLayout widgets: [Widget]) {}
    func widgetGrid(_ gridView: WidgetGridView, cannotAdd widgetType: WidgetType, reason: String) {}
}

// MARK: - Convenience Initializers

public extension Widget {
    /// 快速建立預設配置的 Widget
    static func quick(_ type: WidgetType) -> Widget {
        Widget(type: type)
    }
}

public extension Array where Element == Widget {
    /// 計算總使用格子數
    var totalCellCount: Int {
        filter { $0.enabled }.reduce(0) { $0 + $1.size.cellCount }
    }
    
    /// 是否可以添加指定尺寸的 Widget
    func canAdd(size: WidgetSize) -> Bool {
        totalCellCount + size.cellCount <= LayoutState.totalCells
    }
}
