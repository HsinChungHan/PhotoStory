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
    
    public var availableSizes: [WidgetSize] {
        switch self {
        case .location, .weather, .datetime:
            return [.small, .medium, .tall1x2, .tall1x3]
        case .colorPalette:
            return [.medium, .large, .tall1x2, .wide2x3]
        case .story:
            return [.small, .medium, .large, .extraLarge, .tall1x2, .tall1x3, .wide2x3]
        }
    }
}
