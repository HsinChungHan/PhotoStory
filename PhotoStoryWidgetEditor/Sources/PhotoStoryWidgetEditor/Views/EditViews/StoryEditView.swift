//
//  StoryEditView.swift
//  PhotoStoryWidgetEditor
//
//  心情敘述編輯頁（PRD-Edit-Story）
//

import SwiftUI
import ComposableArchitecture
import PhotoStoryWidgetGrid

public struct StoryEditView: View {
    public let store: StoreOf<WidgetEditorFeature>
    public let widget: PhotoStoryWidgetGrid.Widget
    public let gridStore: StoreOf<WidgetGridFeature>?

    @State private var text: String = ""

    private var maxChars: Int {
        widget.size.storyMaxChars ?? 75
    }

    private var charCount: Int {
        text.count
    }

    public init(store: StoreOf<WidgetEditorFeature>, widget: PhotoStoryWidgetGrid.Widget, gridStore: StoreOf<WidgetGridFeature>? = nil) {
        self.store = store
        self.widget = widget
        self.gridStore = gridStore
        _text = State(initialValue: widget.content?.storyText ?? "")
    }

    public var body: some View {
        WithViewStore(store, observe: { $0 }) { viewStore in
            NavigationStack {
                VStack(spacing: 0) {
                    // 預覽置頂，2×6 grid，與使用者選擇的 size、content 一致
                    previewSection(viewStore: viewStore)
                        .frame(maxWidth: .infinity)
                        .background(Color(.systemGroupedBackground))
                    Form {
                        sizeSection(viewStore: viewStore)
                        textSection
                        fontSection
                    }
                }
                .navigationTitle("心情敘述設定")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("完成") {
                            viewStore.send(.selectWidgetForEdit(nil))
                            applyChanges(viewStore: viewStore)
                        }
                    }
                    ToolbarItem(placement: .destructiveAction) {
                        Button("刪除", role: .destructive) {
                            viewStore.send(.removeWidget(widget.id))
                            viewStore.send(.selectWidgetForEdit(nil))
                        }
                    }
                }
                .onAppear {
                    text = widget.content?.storyText ?? ""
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
        let rows = size.rows
        let cols = size.columns
        let label = "\(rows)×\(cols)"
        let charCount = size.storyMaxChars ?? 0
        let subtitle = "\(charCount)字"
        let isSelected = widget.size == size
        return Button {
            guard widget.type.availableSizes.contains(size) else { return }
            viewStore.send(.updateWidgetConfig(widget.id, WidgetConfig(size: size), nil))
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
        let currentWidget = viewStore.widgets.first { $0.id == widget.id } ?? widget
        var content = currentWidget.content ?? WidgetContent.sample(for: .story)
        content.storyText = String(text.prefix(maxChars))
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

    private var textSection: some View {
        Section {
            TextEditor(text: $text)
                .frame(minHeight: 80)
                .onChange(of: text) { newValue in
                    if newValue.count > maxChars {
                        text = String(newValue.prefix(maxChars))
                    }
                }
        } header: {
            Text("敘述文字")
        } footer: {
            Text("\(charCount)/\(maxChars) 字")
        }
    }

    private var fontSection: some View {
        Section("字體") {
            HStack(spacing: 12) {
                fontButton(label: "預設")
                fontButton(label: "襯線")
                fontButton(label: "手寫")
            }
        }
    }

    private func fontButton(label: String) -> some View {
        Text(label)
            .font(.subheadline)
            .frame(maxWidth: .infinity)
            .padding(8)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(8)
    }

    private func applyChanges(viewStore: ViewStore<WidgetEditorFeature.State, WidgetEditorFeature.Action>) {
        let currentWidget = viewStore.widgets.first { $0.id == widget.id } ?? widget
        var content = currentWidget.content ?? WidgetContent.sample(for: .story)
        content.storyText = String(text.prefix(maxChars))
        viewStore.send(.updateWidgetContent(widget.id, content))
        // 直接同步到 Canvas，確保編輯內容即時反映
        if let gridStore {
            gridStore.send(.layoutChanged(store.withState(\.widgets)))
        }
    }
}
