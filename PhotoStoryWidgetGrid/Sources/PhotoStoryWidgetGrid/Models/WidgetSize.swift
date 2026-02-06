//
//  WidgetSize.swift
//  PhotoStoryWidgetGrid
//
//  Domain Model: Widget 尺寸（對應 05_WidgetSpecs）
//

import Foundation

public enum WidgetSize: String, CaseIterable, Equatable, Sendable {
    case small      // 1×1（row×col）
    case medium     // 1×2（row×col）
    case wide4x1    // 1×4（row×col）
    case wide5x1    // 1×5（row×col）
    case wide6x1    // 1×6（row×col）
    case extraLarge // 2×4（row×col）
    case tall1x2    // 1×2
    case tall1x3    // 1×3
    case wide2x3    // 2×3
    case large      // 2×2（相容用）
    case photo4x6   // 6×4（PhotoWidget 直式，row×col）
    case photo6x4   // 4×6（PhotoWidget 橫式，row×col）
    
    public var rows: Int {
        switch self {
        case .small, .medium, .wide4x1, .wide5x1, .wide6x1: return 1
        case .large, .extraLarge, .tall1x2: return 2
        case .tall1x3, .wide2x3: return 3
        case .photo4x6: return 6
        case .photo6x4: return 4
        }
    }
    
    public var columns: Int {
        switch self {
        case .small, .tall1x2, .tall1x3: return 1
        case .medium, .large, .wide2x3: return 2
        case .wide4x1: return 4
        case .wide5x1: return 5
        case .wide6x1: return 6
        case .extraLarge: return 4
        case .photo4x6: return 4
        case .photo6x4: return 6
        }
    }
    
    public var cellCount: Int { rows * columns }

    /// Photo Widget 的顯示比例（寬:高），符合 PRD 3:2 或 2:3
    public var photoAspectRatio: CGFloat? {
        switch self {
        case .photo4x6: return 4.0 / 6.0   // 2:3 直式
        case .photo6x4: return 6.0 / 4.0   // 3:2 橫式
        default: return nil
        }
    }

    /// 心情敘述 Widget 依尺寸估算的可顯示字數（font 12pt，不截斷）
    /// 以 1×4 約 50 字為基準，依欄寬比例估算
    public var storyMaxChars: Int? {
        switch self {
        case .wide4x1: return 50
        case .wide5x1: return 62
        case .wide6x1: return 75
        default: return nil
        }
    }
}
