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
        widget.content?.locationText ?? "📍 台北市, Taiwan 🇹🇼"
    }
    
    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .regular))
            .lineLimit(1)
            .truncationMode(.tail)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(6)
    }
}
