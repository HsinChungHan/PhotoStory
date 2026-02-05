//
//  WidgetType.swift
//  PhotoStoryWidgetGrid
//
//  Domain Model: Widget 類型枚舉（對應 05_WidgetSpecs）
//

import Foundation

public enum WidgetType: String, CaseIterable, Equatable, Sendable {
    case location
    case weather
    case colorPalette
    case story
    case datetime
    case camera
    case divider
    case photo

    /// 依 05_WidgetSpecs 定義的允許 Grid 格式（row×col）
    /// 各 Widget 小、中、大尺寸對應
    public var availableSizes: [WidgetSize] {
        switch self {
        case .story:
            return [.wide4x1, .wide5x1, .wide6x1]  // 小 1×4、中 1×5、大 1×6
        case .photo:
            return [.photo4x6, .photo6x4]  // 小 6×4 直式、大 4×6 橫式
        case .colorPalette, .camera:
            return [.medium, .wide4x1, .extraLarge]  // 小 1×2、中 1×4、大 2×4
        case .location, .weather, .datetime:
            return [.small, .medium, .wide4x1]  // 小 1×1、中 1×2、大 1×4
        case .divider:
            return [.medium, .wide4x1]  // 小 1×2、大 1×4
        }
    }

    public var displayName: String {
        switch self {
        case .location: return "拍攝地點"
        case .weather: return "拍攝天氣"
        case .colorPalette: return "色塊條"
        case .story: return "心情敘述"
        case .datetime: return "拍攝時間"
        case .camera: return "相機資訊"
        case .divider: return "分割線"
        case .photo: return "照片"
        }
    }
}
