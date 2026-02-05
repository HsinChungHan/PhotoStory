//
//  ColorPaletteWidgetView.swift
//  PhotoStoryWidgetGrid
//
//  色塊條 Widget（PRD-Widget-ColorPalette）
//

import SwiftUI

struct ColorPaletteWidgetView: View {
    let widget: Widget
    
    private var colors: [Color] {
        let hexes = widget.content?.colorPaletteColors ?? ["#3A5F8A", "#7B9E89", "#E8D5B7"]
        return hexes.compactMap { Color(hex: $0) }
    }
    
    private var showHex: Bool {
        widget.content?.colorPaletteShowHex ?? false
    }
    
    private var displayCount: Int {
        let count = colors.count
        switch widget.size {
        case .medium: return min(count, 5)      // 1×2：3–5 色
        case .wide4x1: return min(count, 7)     // 1×4：5–7 色
        case .extraLarge: return min(count, 8)  // 2×4：5–8 色
        default: return min(count, 5)
        }
    }
    
    var body: some View {
        let displayColors = Array(colors.prefix(max(displayCount, 3)))
        VStack(spacing: 2) {
            HStack(spacing: 4) {
                ForEach(Array(displayColors.enumerated()), id: \.offset) { _, color in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(maxHeight: .infinity)
            if showHex, let firstHex = widget.content?.colorPaletteColors?.first {
                Text(firstHex)
                    .font(.system(size: 12, weight: .regular))
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
        }
        .padding(6)
    }
}
