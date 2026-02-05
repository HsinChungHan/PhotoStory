import Foundation
import CoreGraphics

/// Canvas 方向（橫/豎）
public enum CanvasOrientation: String, CaseIterable, Equatable {
    case horizontal  // 3:2
    case vertical    // 2:3

    public var aspectRatio: CGFloat {
        switch self {
        case .horizontal: return 3.0 / 2.0
        case .vertical: return 2.0 / 3.0
        }
    }
}
