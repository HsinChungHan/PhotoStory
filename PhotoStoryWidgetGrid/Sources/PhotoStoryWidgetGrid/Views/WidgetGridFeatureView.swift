//
//  WidgetGridFeatureView.swift
//  PhotoStoryWidgetGrid
//
//  TCA 版 View：以 StoreOf<WidgetGridFeature> 驅動，WithViewStore 訂閱 State、發送 Action
//

import SwiftUI
import ComposableArchitecture

#if os(iOS)
import UIKit
#endif

// MARK: - TCA View

/// Widget 網格主視圖（TCA 版）：接收 Store，依 State 渲染網格與拖動預覽，手勢時發送 Action
public struct WidgetGridFeatureView: View {
    public let store: StoreOf<WidgetGridFeature>
    /// 依 PRD 5.4 計算 cell 比例，使照片區維持 3:2 或 2:3
    public var gridDimensions: (totalCols: Int, totalRows: Int, photoCols: Int, photoRows: Int)?
    @State private var dragFingerLocation: CGPoint?
    @State private var dragStartOffset: CGPoint?

    public init(store: StoreOf<WidgetGridFeature>, gridDimensions: (totalCols: Int, totalRows: Int, photoCols: Int, photoRows: Int)? = nil) {
        self.store = store
        self.gridDimensions = gridDimensions
    }

    public var body: some View {
        WithViewStore(store, observe: { $0 }) { viewStore in
            GeometryReader { geometry in
                let (cellW, cellH) = cellSize(width: geometry.size.width, height: geometry.size.height)
                let cols = CGFloat(LayoutState.columns)
                let rows = CGFloat(LayoutState.rows)
                let gridWidth = cols * cellW
                let gridHeight = rows * cellH
                ZStack(alignment: .topLeading) {
                    // 已放置的 Widget 格子（拖動時隱藏正在拖的 widget，原位置留空）
                    ForEach(viewStore.layoutState.placedWidgets.filter { w in
                        viewStore.dragState.draggingWidget?.id != w.id
                    }) { widget in
                        if let pos = widget.position {
                            placedCell(widget: widget, at: pos, cellW: cellW, cellH: cellH, viewStore: viewStore)
                        }
                    }
                    .animation(.spring(response: 0.35, dampingFraction: 0.8), value: viewStore.layoutState.placedWidgets)
                    // 常駐顯示網格線
                    gridOverlay(cellW: cellW, cellH: cellH)
                    // 拖動預覽：跟隨手指移動，原位置不顯示
                    if viewStore.dragState.isDragging,
                       let widget = viewStore.dragState.draggingWidget {
                        dragPreviewCell(
                            widget: widget,
                            cellW: cellW,
                            cellH: cellH,
                            isValid: viewStore.dragState.isValidPosition,
                            fingerLocation: dragFingerLocation,
                            previewPosition: viewStore.dragState.previewPosition,
                            startOffset: dragStartOffset
                        )
                    }
                }
                .frame(width: gridWidth, height: gridHeight, alignment: .topLeading)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: gridDimensions != nil ? .center : .topLeading)
                .contentShape(Rectangle())
                .background(
                    GeometryReader { geo in
                        Color.clear
                            .onAppear { viewStore.send(.gridSizeChanged(geo.size)) }
                            .onChange(of: geo.size) { viewStore.send(.gridSizeChanged($0)) }
                    }
                )
                .simultaneousGesture(
                    dragGesture(
                        cellW: cellW,
                        cellH: cellH,
                        viewStore: viewStore,
                        dragFingerLocation: $dragFingerLocation,
                        dragStartOffset: $dragStartOffset
                    )
                )
            }
        }
    }

    // MARK: - Helpers

    /// 依 PRD 5.4：cellAspect = photoAspect × photoRows / photoCols，使照片區維持 3:2 或 2:3
    private func cellSize(width: CGFloat, height: CGFloat) -> (CGFloat, CGFloat) {
        let cols = CGFloat(LayoutState.columns)
        let rows = CGFloat(LayoutState.rows)
        if let dims = gridDimensions {
            // 照片區比例正確：cellAspect = (3/2 或 2/3) × photoRows / photoCols
            // 對 photo6x4 與 photo4x6 皆為 1，故使用正方形 cell
            let cell = min(width / cols, height / rows)
            return (cell, cell)
        } else {
            let cellW = width / cols
            let cellH = height / rows
            return (cellW, cellH)
        }
    }

    private func placedCell(widget: Widget, at position: GridPosition, cellW: CGFloat, cellH: CGFloat, viewStore: ViewStore<WidgetGridFeature.State, WidgetGridFeature.Action>) -> some View {
        let x = CGFloat(position.col) * cellW
        let y = CGFloat(position.row) * cellH
        let w = CGFloat(widget.size.columns) * cellW
        let h = CGFloat(widget.size.rows) * cellH
        let onDragStart = {
            triggerHaptic(.medium)
            viewStore.send(.dragStarted(widget))
        }
        return WidgetCellView(
            widget: widget,
            onUpdateContent: { content in
                viewStore.send(.updateWidgetContent(widgetId: widget.id, content))
            },
            onDragStart: widget.type == .photo ? onDragStart : nil
        )
            .frame(width: w, height: h)
            .offset(x: x, y: y)
            .modifier(LongPressDragModifier(widget: widget, onDragStart: onDragStart))
    }

    private func gridOverlay(cellW: CGFloat, cellH: CGFloat) -> some View {
        let cols = LayoutState.columns
        let rows = LayoutState.rows
        return ZStack(alignment: .topLeading) {
            ForEach(0..<(cols + 1), id: \.self) { c in
                Rectangle()
                    .strokeBorder(Color.gray.opacity(0.5), lineWidth: 1)
                    .frame(width: 1, height: cellH * CGFloat(rows))
                    .offset(x: CGFloat(c) * cellW, y: 0)
            }
            ForEach(0..<(rows + 1), id: \.self) { r in
                Rectangle()
                    .strokeBorder(Color.gray.opacity(0.5), lineWidth: 1)
                    .frame(width: cellW * CGFloat(cols), height: 1)
                    .offset(x: 0, y: CGFloat(r) * cellH)
            }
        }
        .allowsHitTesting(false)
    }

    private func dragPreviewCell(
        widget: Widget,
        cellW: CGFloat,
        cellH: CGFloat,
        isValid: Bool,
        fingerLocation: CGPoint?,
        previewPosition: GridPosition?,
        startOffset: CGPoint?
    ) -> some View {
        let w = CGFloat(widget.size.columns) * cellW
        let h = CGFloat(widget.size.rows) * cellH
        let (x, y): (CGFloat, CGFloat) = {
            if let loc = fingerLocation, let offset = startOffset {
                return (loc.x - offset.x, loc.y - offset.y)
            }
            if let pos = previewPosition {
                return (CGFloat(pos.col) * cellW, CGFloat(pos.row) * cellH)
            }
            return (0, 0)
        }()
        let dragScale: CGFloat = 0.85  // 拖曳時縮小 15%，與判斷邏輯一致
        return WidgetCellView(widget: widget, onUpdateContent: nil)
            .frame(width: w, height: h)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(isValid ? Color.green : Color.red, lineWidth: 2)
            )
            .scaleEffect(dragScale, anchor: .topLeading)  // overlay 之後縮放，綠/紅框一併縮小
            .opacity(0.9)
            .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
            .offset(x: x, y: y)
            .allowsHitTesting(false)
    }

    private func dragGesture(
        cellW: CGFloat,
        cellH: CGFloat,
        viewStore: ViewStore<WidgetGridFeature.State, WidgetGridFeature.Action>,
        dragFingerLocation: Binding<CGPoint?>,
        dragStartOffset: Binding<CGPoint?>
    ) -> some Gesture {
        DragGesture(minimumDistance: 8)
            .onChanged { value in
                guard viewStore.dragState.isDragging,
                      let widget = viewStore.dragState.draggingWidget,
                      let pos = widget.position else { return }
                if dragStartOffset.wrappedValue == nil {
                    let widgetTopLeft = CGPoint(x: CGFloat(pos.col) * cellW, y: CGFloat(pos.row) * cellH)
                    dragStartOffset.wrappedValue = CGPoint(
                        x: value.startLocation.x - widgetTopLeft.x,
                        y: value.startLocation.y - widgetTopLeft.y
                    )
                }
                dragFingerLocation.wrappedValue = value.location
                // 使用 widget 左上角所在格子（非手指格子），才能正確偵測與其他 widget 的重疊
                let widgetTopLeft = CGPoint(
                    x: value.location.x - (dragStartOffset.wrappedValue?.x ?? 0),
                    y: value.location.y - (dragStartOffset.wrappedValue?.y ?? 0)
                )
                let col = clampedCol(Int(widgetTopLeft.x / cellW))
                let row = clampedRow(Int(widgetTopLeft.y / cellH))
                let newPos = GridPosition(col: col, row: row)
                if let current = viewStore.dragState.previewPosition, current != newPos {
                    triggerHaptic(.light)
                }
                viewStore.send(.dragMoved(newPos))
            }
            .onEnded { value in
                guard viewStore.dragState.isDragging else { return }
                let dropPosition: GridPosition
                if let pos = viewStore.dragState.previewPosition {
                    dropPosition = pos
                } else if let offset = dragStartOffset.wrappedValue {
                    let widgetTopLeft = CGPoint(x: value.location.x - offset.x, y: value.location.y - offset.y)
                    dropPosition = GridPosition(col: clampedCol(Int(widgetTopLeft.x / cellW)), row: clampedRow(Int(widgetTopLeft.y / cellH)))
                } else {
                    dropPosition = GridPosition(col: clampedCol(Int(value.location.x / cellW)), row: clampedRow(Int(value.location.y / cellH)))
                }
                if let widget = viewStore.dragState.draggingWidget {
                    WidgetGridLogger.logDragEnded(
                        widget: widget,
                        fingerLocation: value.location,
                        dropPosition: dropPosition,
                        isValidPosition: viewStore.dragState.isValidPosition
                    )
                }
                dragFingerLocation.wrappedValue = nil
                dragStartOffset.wrappedValue = nil
                viewStore.send(.dragEnded(dropPosition))
            }
    }

    private func clampedCol(_ col: Int) -> Int {
        min(LayoutState.columns - 1, max(0, col))
    }

    private func clampedRow(_ row: Int) -> Int {
        min(LayoutState.rows - 1, max(0, row))
    }
}

// MARK: - Haptic Feedback

private enum HapticStyle {
    case light
    case medium
}

private func triggerHaptic(_ style: HapticStyle) {
#if os(iOS)
    switch style {
    case .light:
        let gen = UIImpactFeedbackGenerator(style: .light)
        gen.impactOccurred()
    case .medium:
        let gen = UIImpactFeedbackGenerator(style: .medium)
        gen.impactOccurred()
    }
#endif
}

// MARK: - Long Press to Drag

private struct LongPressDragModifier: ViewModifier {
    let widget: Widget
    let onDragStart: () -> Void

    func body(content: Content) -> some View {
        if widget.type == .photo {
            content
        } else {
            content
                .onLongPressGesture(minimumDuration: 0.35, perform: onDragStart)
        }
    }
}

// MARK: - Widget 展示（依 05_WidgetSpecs 渲染各類型內容）

private struct WidgetCellView: View {
    let widget: Widget
    var onUpdateContent: ((WidgetContent) -> Void)? = nil
    var onDragStart: (() -> Void)? = nil

    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.gray.opacity(0.15))
            .overlay(
                widgetContent
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(Color.gray.opacity(0.3), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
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
            PhotoWidgetView(widget: widget, onUpdateContent: onUpdateContent, onLongPressForDrag: onDragStart)
        }
    }
}
