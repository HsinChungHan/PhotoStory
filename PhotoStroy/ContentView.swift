//
//  ContentView.swift
//  PhotoStroy
//
//  Created by Chung Han Hsin on 2026/2/2.
//

import SwiftUI
import PhotoStoryWidgetGrid
import PhotoStoryWidgetEditor
import ComposableArchitecture

struct ContentView: View {
    private let gridStore: StoreOf<WidgetGridFeature> = Store(
        initialState: WidgetGridFeature.State()
    ) {
        WidgetGridFeature()
    }
    private let editorStore: StoreOf<WidgetEditorFeature> = Store(
        initialState: WidgetEditorFeature.State()
    ) {
        WidgetEditorFeature()
    }
    @State private var hasInitializedLayout = false
    @State private var skipEditorToGridSync = false

    var body: some View {
        WithViewStore(editorStore, observe: \.widgets) { widgetsViewStore in
            WithViewStore(gridStore, observe: \.widgets) { gridWidgetsViewStore in
                NavigationStack {
                    VStack(spacing: 0) {
                        WidgetGridFeatureView(store: gridStore)
                            .frame(maxWidth: .infinity)
                        Divider()
                        WidgetControlBarView(store: editorStore, gridStore: gridStore)
                            .frame(maxHeight: 300)
                    }
                    .navigationTitle("Widget Grid")
                    .onAppear {
                        guard !hasInitializedLayout else { return }
                        hasInitializedLayout = true
                        // 一開始為空 canvas，使用者從 Editor 新增 widget
                        let widgets: [PhotoStoryWidgetGrid.Widget] = []
                        gridStore.send(.layoutChanged(widgets))
                        editorStore.send(.widgetsChanged(widgets))
                    }
                    .onChange(of: widgetsViewStore.state.map { "\($0.id)|\($0.enabled)|\($0.size.rawValue)|\($0.content?.storyText ?? "")|\($0.content?.photoImageData?.count ?? 0)" }) { _ in
                        guard !skipEditorToGridSync else {
                            skipEditorToGridSync = false
                            return
                        }
                        gridStore.send(.layoutChanged(widgetsViewStore.state))
                    }
                    .onChange(of: widgetsViewStore.state.count) { _ in
                        guard !skipEditorToGridSync else { return }
                        gridStore.send(.layoutChanged(widgetsViewStore.state))
                    }
                    .onChange(of: gridWidgetsViewStore.state) { newWidgets in
                        skipEditorToGridSync = true
                        editorStore.send(.widgetsChanged(newWidgets))
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
