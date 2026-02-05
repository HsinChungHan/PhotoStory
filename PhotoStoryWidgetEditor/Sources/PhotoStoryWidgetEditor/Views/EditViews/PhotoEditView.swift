//
//  PhotoEditView.swift
//  PhotoStoryWidgetEditor
//
//  照片編輯頁（PRD-Edit-Photo）
//

import SwiftUI
import ComposableArchitecture
import PhotoStoryWidgetGrid
import PhotosUI

public struct PhotoEditView: View {
    public let store: StoreOf<WidgetEditorFeature>
    public let widget: PhotoStoryWidgetGrid.Widget
    public let gridStore: StoreOf<WidgetGridFeature>?

    @State private var selectedItem: PhotosPickerItem?
    @State private var loadedImageData: Data?

    private var displayImage: Data? {
        loadedImageData ?? widget.content?.photoImageData
    }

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
                        selectPhotoSection(viewStore: viewStore)
                        dragHintSection
                    }
                }
                .navigationTitle("照片設定")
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
                .onChange(of: selectedItem) { newItem in
                    Task {
                        guard let item = newItem else { return }
                        if let data = try? await item.loadTransferable(type: Data.self), !data.isEmpty {
                            await MainActor.run {
                                loadedImageData = data
                                var content = widget.content ?? WidgetContent(photoImageData: nil)
                                content.photoImageData = data
                                viewStore.send(.updateWidgetContent(widget.id, content))
                            }
                        }
                    }
                }
            }
        }
    }

    private func sizeSection(viewStore: ViewStore<WidgetEditorFeature.State, WidgetEditorFeature.Action>) -> some View {
        Section("尺寸選擇") {
            HStack(spacing: 12) {
                sizeButton(size: .photo4x6, label: "6×4", subtitle: "直式", viewStore: viewStore)
                sizeButton(size: .photo6x4, label: "4×6", subtitle: "橫式", viewStore: viewStore)
            }
        }
    }

    private func sizeButton(size: WidgetSize, label: String, subtitle: String, viewStore: ViewStore<WidgetEditorFeature.State, WidgetEditorFeature.Action>) -> some View {
        let isSelected = widget.size == size
        return Button {
            guard widget.type.availableSizes.contains(size) else { return }
            viewStore.send(.updateWidgetConfig(widget.id, WidgetConfig(size: size), nil))
            // 直接同步到 Canvas，確保尺寸變更即時反映（reducer 已同步更新 state）
            if let gridStore {
                gridStore.send(.layoutChanged(store.withState(\.widgets)))
            }
        } label: {
            VStack(spacing: 4) {
                Text(label)
                    .font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? Color.accentColor.opacity(0.2) : Color(.secondarySystemBackground))
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }

    private func previewSection(viewStore: ViewStore<WidgetEditorFeature.State, WidgetEditorFeature.Action>) -> some View {
        // 使用 store 中的最新 widget（含使用者選擇的尺寸與照片）
        let currentWidget = viewStore.widgets.first { $0.id == widget.id } ?? widget
        let imageData = loadedImageData ?? currentWidget.content?.photoImageData
        var content = currentWidget.content ?? WidgetContent(photoImageData: nil)
        content.photoImageData = imageData
        var previewWidget = currentWidget
        previewWidget.content = content
        return VStack(alignment: .leading, spacing: 0) {
            GeometryReader { geo in
                if let gridStore {
                    WithViewStore(gridStore, observe: \.gridSize) { gridSizeViewStore in
                        WidgetPreviewGridView(
                            gridSize: gridSizeViewStore.state,
                            availableWidth: geo.size.width,
                            widget: previewWidget
                        )
                    }
                } else {
                    WidgetPreviewGridView(
                        gridSize: nil,
                        availableWidth: geo.size.width,
                        widget: previewWidget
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

    private func selectPhotoSection(viewStore: ViewStore<WidgetEditorFeature.State, WidgetEditorFeature.Action>) -> some View {
        Section {
            PhotosPicker(
                selection: $selectedItem,
                matching: .images
            ) {
                Label("選擇照片", systemImage: "photo.on.rectangle.angled")
            }
            Text("點擊開啟相簿，選擇要顯示的照片")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private var dragHintSection: some View {
        Section {
            Text("長按 Canvas 上照片左上角 ⋮⋮ 手柄（約 0.35 秒）可拖曳調整位置")
                .font(.caption)
                .foregroundColor(.secondary)
        } header: {
            Text("拖曳說明")
        }
    }
}
