import Foundation
import CoreGraphics

/// 輸出格式（沖印尺寸）
public enum OutputFormat: String, CaseIterable, Equatable {
    case inch2x3
    case inch4x6
    case inch6x4
    case inch3x5
    case inch4_5x6
    case inch6x8
    case inch5x7
    case inch8x10
    case inch10x12
    case inch12x18

    public var aspectRatio: CGFloat {
        switch self {
        case .inch2x3, .inch4x6, .inch12x18: return 2.0 / 3.0
        case .inch6x4: return 3.0 / 2.0
        case .inch3x5: return 3.0 / 5.0
        case .inch4_5x6, .inch6x8: return 3.0 / 4.0
        case .inch5x7: return 5.0 / 7.0
        case .inch8x10: return 4.0 / 5.0
        case .inch10x12: return 5.0 / 6.0
        }
    }

    public var dimensionsInch: (width: CGFloat, height: CGFloat) {
        switch self {
        case .inch2x3: return (2, 3)
        case .inch4x6: return (4, 6)
        case .inch6x4: return (6, 4)
        case .inch3x5: return (3, 5)
        case .inch4_5x6: return (4.5, 6)
        case .inch6x8: return (6, 8)
        case .inch5x7: return (5, 7)
        case .inch8x10: return (8, 10)
        case .inch10x12: return (10, 12)
        case .inch12x18: return (12, 18)
        }
    }
}
