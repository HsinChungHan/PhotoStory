//
//  StoryWidgetView.swift
//  PhotoStoryWidgetGrid
//
//  心情敘述 Widget（PRD-Widget-Story）
//

import SwiftUI

struct StoryWidgetView: View {
    let widget: Widget
    
    private var text: String {
        let raw = widget.content?.storyText ?? "那天下午，河岸邊的光線特別溫柔 😊"
        return "\"\(raw)\""
    }
    
    private var lineLimit: Int {
        widget.size == .extraLarge ? 4 : 2
    }
    
    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .regular))
            .lineLimit(lineLimit)
            .truncationMode(.tail)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(6)
    }
}
