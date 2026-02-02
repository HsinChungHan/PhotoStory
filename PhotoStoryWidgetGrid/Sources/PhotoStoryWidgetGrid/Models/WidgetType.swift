//
//  WidgetType.swift
//  PhotoStoryWidgetGrid
//
//  Domain Model: Widget 類型枚舉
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

    public var availableSizes: [WidgetSize] {
        switch self {
        case .location, .weather, .datetime:
            return [.small, .medium, .tall1x2, .tall1x3]
        case .colorPalette, .camera:
            return [.medium, .large, .tall1x2, .wide2x3]
        case .story:
            return [.small, .medium, .large, .extraLarge, .tall1x2, .tall1x3, .wide2x3]
        case .divider:
            return [.medium, .large]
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
        }
    }
}
