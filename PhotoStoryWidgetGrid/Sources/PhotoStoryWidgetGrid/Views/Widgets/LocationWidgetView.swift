//
//  LocationWidgetView.swift
//  PhotoStoryWidgetGrid
//
//  拍攝地點 Widget（PRD-Widget-Location）
//

import SwiftUI

struct LocationWidgetView: View {
    let widget: Widget
    
    private var text: String {
        widget.content?.locationText ?? (widget.size == .wide4x1
            ? "📍 台北市信義區信義路五段7號, Taiwan 🇹🇼"
            : "📍 台北市, Taiwan 🇹🇼")
    }
    
    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .regular))
            .lineLimit(widget.size == .wide4x1 ? 1 : (widget.size == .small ? 1 : 2))
            .truncationMode(.tail)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(6)
    }
}
