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
                        WidgetControlBarView(store: editorStore)
                            .frame(maxHeight: 300)
                    }
                    .navigationTitle("Widget Grid")
                    .onAppear {
                        guard !hasInitializedLayout else { return }
                        hasInitializedLayout = true
                        let widgets: [PhotoStoryWidgetGrid.Widget] = [
                            .init(type: .story, size: .small),
                            .init(type: .weather, size: .small),
                            .init(type: .location, size: .medium),
                            .init(type: .datetime, size: .medium),
                        ]
                        gridStore.send(.layoutChanged(widgets))
                        editorStore.send(.widgetsChanged(widgets))
                    }
                    .onChange(of: widgetsViewStore.state) { _, newWidgets in
                        guard !skipEditorToGridSync else {
                            skipEditorToGridSync = false
                            return
                        }
                        gridStore.send(.layoutChanged(newWidgets))
                    }
                    .onChange(of: gridWidgetsViewStore.state) { _, newWidgets in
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
