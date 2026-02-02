//
//  WidgetStyle.swift
//  PhotoStoryWidgetEditor
//
//  Widget 顯示樣式（顏色、透明度）
//

import Foundation

/// Widget 顯示樣式
public struct WidgetStyle: Equatable, Sendable {
    public var colorHex: String?
    public var opacity: Double?

    public init(colorHex: String? = nil, opacity: Double? = nil) {
        self.colorHex = colorHex
        self.opacity = opacity
    }
}
