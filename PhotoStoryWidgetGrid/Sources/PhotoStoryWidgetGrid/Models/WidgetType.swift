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

    /// 依 05_WidgetSpecs 定義的允許 Grid 格式
    public var availableSizes: [WidgetSize] {
        switch self {
        case .location, .weather, .datetime:
            return [.small, .medium, .wide4x1]  // 1×1, 2×1, 4×1
        case .colorPalette, .camera:
            return [.medium, .wide4x1, .extraLarge]  // 2×1, 4×1, 4×2
        case .story:
            return [.wide4x1, .extraLarge]  // 4×1, 4×2
        case .divider:
            return [.medium, .wide4x1]  // 2×1, 4×1
        case .photo:
            return [.photo6x4]  // 6×4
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
