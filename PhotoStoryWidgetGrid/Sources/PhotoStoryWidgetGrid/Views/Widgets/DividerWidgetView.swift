//
//  DividerWidgetView.swift
//  PhotoStoryWidgetGrid
//
//  分割線 Widget（PRD-Widget-Divider）
//

import SwiftUI

struct DividerWidgetView: View {
    let widget: Widget
    
    private var color: Color {
        let hex = widget.content?.dividerColorHex ?? "#999999"
        return Color(hex: hex) ?? .gray
    }
    
    private var style: WidgetContent.DividerStyle {
        widget.content?.dividerStyle ?? .solid
    }
    
    var body: some View {
        Group {
            switch style {
            case .solid:
                Rectangle()
                    .fill(color)
                    .frame(height: 2)
            case .dashed:
                GeometryReader { geo in
                    Path { path in
                        let y = geo.size.height / 2
                        var x: CGFloat = 0
                        while x < geo.size.width {
                            path.move(to: CGPoint(x: x, y: y))
                            path.addLine(to: CGPoint(x: min(x + 4, geo.size.width), y: y))
                            x += 8
                        }
                    }
                    .stroke(color, style: StrokeStyle(lineWidth: 2))
                }
                .frame(height: 2)
            case .double:
                VStack(spacing: 2) {
                    Rectangle().fill(color).frame(height: 1)
                    Rectangle().fill(color).frame(height: 1)
                }
                .frame(height: 4)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
