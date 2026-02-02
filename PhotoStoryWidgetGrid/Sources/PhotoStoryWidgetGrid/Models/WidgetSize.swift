//
//  WidgetSize.swift
//  PhotoStoryWidgetGrid
//
//  Domain Model: Widget 尺寸（S/M/L/XL）
//

import Foundation

public enum WidgetSize: String, CaseIterable, Equatable, Sendable {
    case small      // 1x1
    case medium     // 2x1
    case large      // 2x2
    case extraLarge // 4x2
    case tall1x2    // 1x2
    case tall1x3    // 1x3
    case wide2x3    // 2x3
    
    public var rows: Int {
        switch self {
        case .small, .medium: return 1
        case .large, .extraLarge, .tall1x2: return 2
        case .tall1x3, .wide2x3: return 3
        }
    }
    
    public var columns: Int {
        switch self {
        case .small, .tall1x2, .tall1x3: return 1
        case .medium, .large, .wide2x3: return 2
        case .extraLarge: return 4
        }
    }
    
    public var cellCount: Int { rows * columns }
}
