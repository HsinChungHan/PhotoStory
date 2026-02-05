//
//  WidgetPreviewGridView.swift
//  PhotoStoryWidgetGrid
//
//  編輯頁預覽：2×6 grid，顯示與使用者選擇一致的 widget（不可互動）
//

import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

/// 編輯頁 Widget 預覽 Grid（2×6，與 Widget Grid 一致）
public struct WidgetPreviewGridView: View {
    let gridSize: CGSize?
    let availableWidth: CGFloat
    let widget: Widget

    private static let previewRows = 2
    private static let previewColumns = 6

    public init(gridSize: CGSize?, availableWidth: CGFloat, widget: Widget) {
        self.gridSize = gridSize
        self.availableWidth = availableWidth
        self.widget = widget
    }

    public var body: some View {
        Group {
            if let gridSize, gridSize.width > 0, gridSize.height > 0 {
                let previewWidth = min(gridSize.width, availableWidth)
                let previewHeight = previewWidth * CGFloat(Self.previewRows) / CGFloat(Self.previewColumns)
                let cellW = previewWidth / CGFloat(Self.previewColumns)
                let cellH = previewHeight / CGFloat(Self.previewRows)
                // 限制不超出預覽區域（如 photo 4×6 在 2×6 grid 中需縮放）
                let widgetW = min(CGFloat(widget.size.columns) * cellW, previewWidth)
                let widgetH = min(CGFloat(widget.size.rows) * cellH, previewHeight)
                ZStack(alignment: .topLeading) {
                    gridOverlay(cellW: cellW, cellH: cellH)
                    previewWidgetCell(width: widgetW, height: widgetH)
                }
                .frame(width: previewWidth, height: previewHeight)
            } else {
                GeometryReader { geo in
                    let cellW = geo.size.width / CGFloat(Self.previewColumns)
                    let cellH = geo.size.height / CGFloat(Self.previewRows)
                    let widgetW = min(CGFloat(widget.size.columns) * cellW, geo.size.width)
                    let widgetH = min(CGFloat(widget.size.rows) * cellH, geo.size.height)
                    ZStack(alignment: .topLeading) {
                        gridOverlay(cellW: cellW, cellH: cellH)
                        previewWidgetCell(width: widgetW, height: widgetH)
                    }
                }
                .aspectRatio(CGFloat(Self.previewColumns) / CGFloat(Self.previewRows), contentMode: .fit)
            }
        }
    }

    private func gridOverlay(cellW: CGFloat, cellH: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(0..<(Self.previewColumns + 1), id: \.self) { c in
                Rectangle()
                    .strokeBorder(Color.gray.opacity(0.3), lineWidth: 1)
                    .frame(width: 1, height: cellH * CGFloat(Self.previewRows))
                    .offset(x: CGFloat(c) * cellW, y: 0)
            }
            ForEach(0..<(Self.previewRows + 1), id: \.self) { r in
                Rectangle()
                    .strokeBorder(Color.gray.opacity(0.3), lineWidth: 1)
                    .frame(width: cellW * CGFloat(Self.previewColumns), height: 1)
                    .offset(x: 0, y: CGFloat(r) * cellH)
            }
        }
    }

    @ViewBuilder
    private func previewWidgetCell(width: CGFloat, height: CGFloat) -> some View {
        let cellContent = widgetContent
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.gray.opacity(0.15))
            .overlay(
                cellContent
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(Color.gray.opacity(0.3), lineWidth: 1)
            )
            .frame(width: width, height: height)
    }

    @ViewBuilder
    private var widgetContent: some View {
        switch widget.type {
        case .colorPalette:
            ColorPaletteWidgetView(widget: widget)
        case .location:
            LocationWidgetView(widget: widget)
        case .datetime:
            DatetimeWidgetView(widget: widget)
        case .camera:
            CameraWidgetView(widget: widget)
        case .story:
            StoryWidgetView(widget: widget)
        case .weather:
            WeatherWidgetView(widget: widget)
        case .divider:
            DividerWidgetView(widget: widget)
        case .photo:
            photoPreviewContent
        }
    }

    @ViewBuilder
    private var photoPreviewContent: some View {
        if let data = widget.content?.photoImageData,
           let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                .clipped()
        } else {
            VStack(spacing: 8) {
                Image(systemName: "photo.on.rectangle.angled")
                    .font(.system(size: 32))
                    .foregroundColor(.gray)
                Text("點擊選擇照片")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
