//
//  WidgetSize.swift
//  PhotoStoryWidgetGrid
//
//  Domain Model: Widget 尺寸（對應 05_WidgetSpecs）
//

import Foundation

public enum WidgetSize: String, CaseIterable, Equatable, Sendable {
    case small      // 1×1
    case medium     // 2×1
    case wide4x1    // 4×1
    case extraLarge // 4×2
    case tall1x2    // 1×2
    case tall1x3    // 1×3
    case wide2x3    // 2×3
    case large      // 2×2（相容用）
    case photo6x4   // 6×4（PhotoWidget 專用）
    
    public var rows: Int {
        switch self {
        case .small, .medium, .wide4x1: return 1
        case .large, .extraLarge, .tall1x2: return 2
        case .tall1x3, .wide2x3: return 3
        case .photo6x4: return 4
        }
    }
    
    public var columns: Int {
        switch self {
        case .small, .tall1x2, .tall1x3: return 1
        case .medium, .large, .wide2x3: return 2
        case .wide4x1, .extraLarge: return 4
        case .photo6x4: return 6
        }
    }
    
    public var cellCount: Int { rows * columns }
}
