//
//  CameraWidgetView.swift
//  PhotoStoryWidgetGrid
//
//  相機資訊 Widget（PRD-Widget-Camera）
//

import SwiftUI

struct CameraWidgetView: View {
    let widget: Widget
    
    private var text: String {
        widget.content?.cameraText ?? "Sony α7 IV · 54mm f/2.8 1/125s ISO 400"
    }
    
    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .regular))
            .lineLimit(widget.size == .extraLarge ? 4 : (widget.size == .wide4x1 ? 2 : 1))
            .truncationMode(.tail)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(6)
    }
}
