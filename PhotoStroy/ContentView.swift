//
//  ContentView.swift
//  PhotoStroy
//
//  Created by Chung Han Hsin on 2026/2/2.
//

import SwiftUI
import PhotoStoryWidgetGrid
import ComposableArchitecture

struct ContentView: View {
    private let store: StoreOf<WidgetGridFeature> = Store(
        initialState: WidgetGridFeature.State()
    ) {
        WidgetGridFeature()
    }
    @State private var hasInitializedLayout = false

    var body: some View {
        NavigationStack {
            WidgetGridFeatureView(store: store)
                .frame(maxWidth: .infinity)
                .navigationTitle("Widget Grid")
                .onAppear {
                    // 僅在首次出現時初始化，避免覆蓋 swap 後的 layout
                    guard !hasInitializedLayout else { return }
                    hasInitializedLayout = true
                    let widgets: [PhotoStoryWidgetGrid.Widget] = [
                        .init(type: .story, size: .small),      // 1x1
                        .init(type: .weather, size: .small),   // 1x1
                        .init(type: .story, size: .large),     // 2x2
                        .init(type: .colorPalette, size: .large), // 2x2
                        .init(type: .story, size: .wide2x3),   // 2x3
                        .init(type: .location, size: .tall1x2),   // 1x2
                        .init(type: .datetime, size: .tall1x2),   // 1x2
                        .init(type: .weather, size: .tall1x3),    // 1x3
                        .init(type: .location, size: .medium),    // 2x1
                    ]
                    store.send(.layoutChanged(widgets))
                }
        }
    }
}

#Preview {
    ContentView()
}
