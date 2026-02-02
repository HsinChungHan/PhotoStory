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
                    // 依 05_WidgetSpecs 定義，每種 widget 展示不同 size
                    let widgets: [PhotoStoryWidgetGrid.Widget] = [
                        // 色塊條：2×1, 4×1, 4×2
                        .init(type: .colorPalette, size: .medium),
                        .init(type: .colorPalette, size: .wide4x1),
                        .init(type: .colorPalette, size: .extraLarge),
                        // 拍攝地點：1×1, 2×1, 4×1
                        .init(type: .location, size: .small, content: .init(locationText: "📍 台北")),
                        .init(type: .location, size: .medium),
                        .init(type: .location, size: .wide4x1, content: .init(locationText: "📍 台北市信義區信義路五段7號, Taiwan 🇹🇼")),
                        // 拍攝時間：1×1, 2×1, 4×1
                        .init(type: .datetime, size: .small),
                        .init(type: .datetime, size: .medium),
                        .init(type: .datetime, size: .wide4x1),
                        // 拍攝天氣：1×1, 2×1, 4×1
                        .init(type: .weather, size: .small),
                        .init(type: .weather, size: .medium),
                        .init(type: .weather, size: .wide4x1),
                        // 相機資訊：2×1, 4×1, 4×2
                        .init(type: .camera, size: .medium),
                        .init(type: .camera, size: .wide4x1),
                        .init(type: .camera, size: .extraLarge),
                        // 心情敘述：4×1, 4×2
                        .init(type: .story, size: .wide4x1),
                        .init(type: .story, size: .extraLarge),
                        // 分割線：2×1, 4×1
                        .init(type: .divider, size: .medium),
                        .init(type: .divider, size: .wide4x1),
                    ]
                    store.send(.layoutChanged(widgets))
                }
        }
    }
}

#Preview {
    ContentView()
}
