//
//  WidgetListItemView.swift
//  PhotoStoryWidgetEditor
//
//  Widget 列表項：拖拽手柄、內容、顯示/隱藏、刪除
//

import SwiftUI
import PhotoStoryWidgetGrid

struct WidgetListItemView: View {
    let widget: PhotoStoryWidgetGrid.Widget
    let onToggleVisibility: () -> Void
    let onRemove: () -> Void
    let onSelect: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "line.3.horizontal")
                .foregroundColor(.gray)
                .font(.body)

            Button(action: onSelect) {
                HStack {
                    widgetIcon
                    Text(widgetSummary)
                        .font(.system(size: 14))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    Spacer()
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(8)
            }
            .buttonStyle(.plain)

            Button(action: onToggleVisibility) {
                Image(systemName: widget.enabled ? "eye.fill" : "eye.slash.fill")
                    .foregroundColor(widget.enabled ? .blue : .gray)
            }

            Button(action: onRemove) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
        }
        .padding(8)
        .background(widget.enabled ? Color.clear : Color.gray.opacity(0.2))
        .cornerRadius(8)
    }

    private var widgetIcon: some View {
        Group {
            switch widget.type {
            case .colorPalette: Image(systemName: "paintpalette.fill")
            case .location: Image(systemName: "location.fill")
            case .datetime: Image(systemName: "calendar")
            case .camera: Image(systemName: "camera.fill")
            case .story: Image(systemName: "text.quote")
            case .weather: Image(systemName: "cloud.sun.fill")
            case .divider: Image(systemName: "minus")
            case .photo: Image(systemName: "photo.on.rectangle.angled")
            }
        }
        .foregroundColor(.secondary)
        .frame(width: 24, alignment: .center)
    }

    private var widgetSummary: String {
        switch widget.type {
        case .colorPalette: return "色塊條"
        case .location: return "拍攝地點"
        case .datetime: return "拍攝時間"
        case .camera: return "相機資訊"
        case .story: return "心情敘述"
        case .weather: return "拍攝天氣"
        case .divider: return "分割線"
        case .photo: return "照片"
        }
    }
}
