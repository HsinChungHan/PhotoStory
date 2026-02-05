//
//  WidgetEditView.swift
//  PhotoStoryWidgetEditor
//
//  依 Widget 類型顯示對應的編輯頁（PRD-Edit）
//

import SwiftUI
import ComposableArchitecture
import PhotoStoryWidgetGrid

public struct WidgetEditView: View {
    public let store: StoreOf<WidgetEditorFeature>
    public let gridStore: StoreOf<WidgetGridFeature>?

    public init(store: StoreOf<WidgetEditorFeature>, gridStore: StoreOf<WidgetGridFeature>? = nil) {
        self.store = store
        self.gridStore = gridStore
    }

    public var body: some View {
        WithViewStore(store, observe: { $0 }) { viewStore in
            if let widgetId = viewStore.selectedWidgetId,
               let widget = viewStore.widgets.first(where: { $0.id == widgetId }) {
                editView(for: widget)
            } else {
                EmptyView()
            }
        }
    }

    @ViewBuilder
    private func editView(for widget: PhotoStoryWidgetGrid.Widget) -> some View {
        Group {
            switch widget.type {
            case .story:
                StoryEditView(store: store, widget: widget, gridStore: gridStore)
            case .photo:
                PhotoEditView(store: store, widget: widget, gridStore: gridStore)
            case .colorPalette:
                ColorPaletteEditView(store: store, widget: widget, gridStore: gridStore)
            case .location:
                LocationEditView(store: store, widget: widget, gridStore: gridStore)
            case .datetime:
                DatetimeEditView(store: store, widget: widget, gridStore: gridStore)
            case .camera:
                CameraEditView(store: store, widget: widget, gridStore: gridStore)
            case .weather:
                WeatherEditView(store: store, widget: widget, gridStore: gridStore)
            case .divider:
                DividerEditView(store: store, widget: widget, gridStore: gridStore)
            }
        }
    }
}
