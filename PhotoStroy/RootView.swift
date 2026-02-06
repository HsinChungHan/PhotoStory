//
//  RootView.swift
//  PhotoStroy
//
//  根視圖：先顯示 Canvas 設定頁，完成後進入 Widget Grid
//

import SwiftUI
import PhotoStoryWidgetGrid
import PhotoStoryWidgetEditor
import PhotoStoryCanvasOutput
import ComposableArchitecture

struct RootView: View {
    @State private var hasCompletedCanvasSetup = false

    private let canvasOutputStore: StoreOf<CanvasOutputFeature> = Store(
        initialState: CanvasOutputFeature.State()
    ) {
        CanvasOutputFeature()
    }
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

    var body: some View {
        if hasCompletedCanvasSetup {
            WidgetGridView(
                canvasOutputStore: canvasOutputStore,
                gridStore: gridStore,
                editorStore: editorStore,
                onBackToSetup: { hasCompletedCanvasSetup = false }
            )
        } else {
            CanvasSetupView(store: canvasOutputStore) {
                hasCompletedCanvasSetup = true
            }
        }
    }
}

#Preview {
    RootView()
}
