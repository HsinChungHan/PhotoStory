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
    
    private var lineLimit: Int {
        widget.size.rows >= 2 ? 4 : 2  // 2×4 可多行
    }

    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .regular))
            .lineLimit(lineLimit)
            .truncationMode(.tail)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(6)
    }
}
