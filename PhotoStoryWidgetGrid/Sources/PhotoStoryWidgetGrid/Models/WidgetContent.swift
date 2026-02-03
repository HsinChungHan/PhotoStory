//
//  WidgetContent.swift
//  PhotoStoryWidgetGrid
//
//  各 Widget 的顯示內容（對應 05_WidgetSpecs）
//

import Foundation

/// 各 Widget 類型的顯示內容，用於渲染
public struct WidgetContent: Equatable, Sendable {
    public var colorPaletteColors: [String]?  // HEX 色碼，如 "#3A5F8A"
    public var colorPaletteShowHex: Bool
    public var photoImageData: Data?  // PhotoWidget 選取的圖片資料
    public var locationText: String?
    public var datetime: Date?
    public var cameraText: String?
    public var storyText: String?
    public var weatherEmoji: String?
    public var weatherTemp: String?
    public var weatherDesc: String?
    public var weatherHumidity: String?
    public var weatherWind: String?
    public var dividerColorHex: String?
    public var dividerStyle: DividerStyle
    
    public enum DividerStyle: String, Equatable, Sendable {
        case solid
        case dashed
        case double
    }
    
    public init(
        colorPaletteColors: [String]? = nil,
        colorPaletteShowHex: Bool = false,
        photoImageData: Data? = nil,
        locationText: String? = nil,
        datetime: Date? = nil,
        cameraText: String? = nil,
        storyText: String? = nil,
        weatherEmoji: String? = nil,
        weatherTemp: String? = nil,
        weatherDesc: String? = nil,
        weatherHumidity: String? = nil,
        weatherWind: String? = nil,
        dividerColorHex: String? = nil,
        dividerStyle: DividerStyle = .solid
    ) {
        self.colorPaletteColors = colorPaletteColors
        self.colorPaletteShowHex = colorPaletteShowHex
        self.photoImageData = photoImageData
        self.locationText = locationText
        self.datetime = datetime
        self.cameraText = cameraText
        self.storyText = storyText
        self.weatherEmoji = weatherEmoji
        self.weatherTemp = weatherTemp
        self.weatherDesc = weatherDesc
        self.weatherHumidity = weatherHumidity
        self.weatherWind = weatherWind
        self.dividerColorHex = dividerColorHex
        self.dividerStyle = dividerStyle
    }
    
    /// 依 Widget 類型產生預設範例內容
    public static func sample(for type: WidgetType) -> WidgetContent {
        switch type {
        case .colorPalette:
            return WidgetContent(
                colorPaletteColors: ["#3A5F8A", "#7B9E89", "#E8D5B7", "#C4A77D", "#8B7355", "#5C4033"],
                colorPaletteShowHex: false
            )
        case .location:
            return WidgetContent(locationText: "📍 台北市, Taiwan 🇹🇼")
        case .datetime:
            return WidgetContent(datetime: Date())
        case .camera:
            return WidgetContent(cameraText: "Sony α7 IV · 54mm f/2.8 1/125s ISO 400")
        case .story:
            return WidgetContent(storyText: "那天下午，河岸邊的光線特別溫柔，我在這裡待了很久 😊")
        case .weather:
            return WidgetContent(
                weatherEmoji: "☀️",
                weatherTemp: "28°C",
                weatherDesc: "晴天",
                weatherHumidity: "65%",
                weatherWind: "NE 12 km/h"
            )
        case .divider:
            return WidgetContent(
                dividerColorHex: "#999999",
                dividerStyle: .solid
            )
        case .photo:
            return WidgetContent(photoImageData: nil)
        }
    }
}
