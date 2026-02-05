//
//  DatetimeEditView.swift
//  PhotoStoryWidgetEditor
//
//  拍攝時間編輯頁（PRD-Edit-Datetime）
//

import SwiftUI
import ComposableArchitecture
import PhotoStoryWidgetGrid

public struct DatetimeEditView: View {
    public let store: StoreOf<WidgetEditorFeature>
    public let widget: PhotoStoryWidgetGrid.Widget
    public let gridStore: StoreOf<WidgetGridFeature>?

    public init(store: StoreOf<WidgetEditorFeature>, widget: PhotoStoryWidgetGrid.Widget, gridStore: StoreOf<WidgetGridFeature>? = nil) {
        self.store = store
        self.widget = widget
        self.gridStore = gridStore
    }

    public var body: some View {
        WithViewStore(store, observe: { $0 }) { viewStore in
            NavigationStack {
                VStack(spacing: 0) {
                    previewSection(viewStore: viewStore)
                        .frame(maxWidth: .infinity)
                        .background(Color(.systemGroupedBackground))
                    Form {
                        sizeSection(viewStore: viewStore)
                    }
                }
                .navigationTitle("拍攝時間設定")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("完成") {
                            viewStore.send(.selectWidgetForEdit(nil))
                        }
                    }
                    ToolbarItem(placement: .destructiveAction) {
                        Button("刪除", role: .destructive) {
                            viewStore.send(.removeWidget(widget.id))
                            viewStore.send(.selectWidgetForEdit(nil))
                        }
                    }
                }
            }
        }
    }

    private func sizeSection(viewStore: ViewStore<WidgetEditorFeature.State, WidgetEditorFeature.Action>) -> some View {
        Section("尺寸選擇") {
            HStack(spacing: 12) {
                ForEach(widget.type.availableSizes, id: \.self) { size in
                    sizeButton(size: size, viewStore: viewStore)
                }
            }
        }
    }

    private func sizeButton(size: WidgetSize, viewStore: ViewStore<WidgetEditorFeature.State, WidgetEditorFeature.Action>) -> some View {
        let isSelected = widget.size == size
        let label = "\(size.rows)×\(size.columns)"
        return Button {
            viewStore.send(.updateWidgetConfig(widget.id, WidgetConfig(size: size), nil))
            if let gridStore {
                gridStore.send(.layoutChanged(store.withState(\.widgets)))
            }
        } label: {
            Text(label)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(isSelected ? Color.accentColor.opacity(0.2) : Color(.secondarySystemBackground))
                .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func previewSection(viewStore: ViewStore<WidgetEditorFeature.State, WidgetEditorFeature.Action>) -> some View {
        let currentWidget = viewStore.widgets.first { $0.id == widget.id } ?? widget
        VStack(alignment: .leading, spacing: 0) {
            GeometryReader { geo in
                if let gridStore {
                    WithViewStore(gridStore, observe: \.gridSize) { gridSizeViewStore in
                        WidgetPreviewGridView(
                            gridSize: gridSizeViewStore.state,
                            availableWidth: geo.size.width,
                            widget: currentWidget
                        )
                    }
                } else {
                    WidgetPreviewGridView(
                        gridSize: nil,
                        availableWidth: geo.size.width,
                        widget: currentWidget
                    )
                }
            }
            .aspectRatio(CGFloat(6) / CGFloat(2), contentMode: .fit)
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .frame(maxWidth: .infinity)
        .allowsHitTesting(false)
    }

    private var formattedDateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日 HH:mm"
        return formatter.string(from: widget.content?.datetime ?? Date())
    }
}
