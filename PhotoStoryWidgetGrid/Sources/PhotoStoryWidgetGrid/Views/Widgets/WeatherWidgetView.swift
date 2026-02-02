//
//  WeatherWidgetView.swift
//  PhotoStoryWidgetGrid
//
//  拍攝天氣 Widget（PRD-Widget-Weather）
//

import SwiftUI

struct WeatherWidgetView: View {
    let widget: Widget
    
    private var displayText: String {
        let emoji = widget.content?.weatherEmoji ?? "☀️"
        let temp = widget.content?.weatherTemp ?? "28°C"
        let desc = widget.content?.weatherDesc ?? "晴天"
        let humidity = widget.content?.weatherHumidity ?? "65%"
        let wind = widget.content?.weatherWind ?? "NE 12 km/h"
        switch widget.size {
        case .small:
            return "\(emoji) \(temp)"
        case .wide4x1:
            return "\(emoji) \(temp) \(desc) 濕度 \(humidity) \(wind)"
        default:
            return "\(emoji) \(temp) \(desc)"
        }
    }
    
    var body: some View {
        Text(displayText)
            .font(.system(size: 12, weight: .regular))
            .lineLimit(1)
            .truncationMode(.tail)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(6)
    }
}
