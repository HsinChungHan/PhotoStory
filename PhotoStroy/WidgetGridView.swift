//
//  WidgetGridView.swift
//  PhotoStroy
//
//  Widget Grid 編輯頁：依 Canvas 方向調整預覽比例
//

import SwiftUI
import PhotoStoryWidgetGrid
import PhotoStoryWidgetEditor
import PhotoStoryCanvasOutput
import ComposableArchitecture

struct WidgetGridView: View {
    let canvasOutputStore: StoreOf<CanvasOutputFeature>
    let gridStore: StoreOf<WidgetGridFeature>
    let editorStore: StoreOf<WidgetEditorFeature>
    let onBackToSetup: () -> Void

    @State private var hasInitializedLayout = false
    @State private var skipEditorToGridSync = false
    @State private var showOutputSheet = false

    var body: some View {
        WithViewStore(editorStore, observe: \.widgets) { widgetsViewStore in
            WithViewStore(gridStore, observe: \.widgets) { gridWidgetsViewStore in
                WithViewStore(canvasOutputStore, observe: { $0 }) { canvasViewStore in
                    NavigationStack {
                        VStack(spacing: 0) {
                            gridSection(
                                canvasAspect: canvasViewStore.canvasConfig.canvasOrientation.aspectRatio,
                                gridDimensions: canvasViewStore.gridDimensions
                            )
                            Divider()
                            WidgetControlBarView(store: editorStore, gridStore: gridStore)
                                .frame(maxHeight: 300)
                        }
                        .navigationTitle("Widget Grid")
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("畫布設定") {
                                    onBackToSetup()
                                }
                            }
                            ToolbarItem(placement: .primaryAction) {
                                Button("輸出") {
                                    showOutputSheet = true
                                }
                            }
                        }
                        .sheet(isPresented: $showOutputSheet) {
                            outputSheetContent
                        }
                        .onAppear {
                            guard !hasInitializedLayout else { return }
                            hasInitializedLayout = true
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

    private func gridSection(canvasAspect: CGFloat, gridDimensions: CanvasGridDimensions?) -> some View {
        let dims: (totalCols: Int, totalRows: Int, photoCols: Int, photoRows: Int)? = gridDimensions.map {
            ($0.totalCols, $0.totalRows, $0.photoCols, $0.photoRows)
        }
        return WidgetGridFeatureView(store: gridStore, gridDimensions: dims)
            .aspectRatio(canvasAspect, contentMode: .fit)
            .frame(maxWidth: .infinity)
    }

    private var outputSheetContent: some View {
        WithViewStore(canvasOutputStore, observe: { $0 }) { canvasViewStore in
            NavigationStack {
                ScrollView {
                    VStack(spacing: 24) {
                        OutputPreviewView(store: canvasOutputStore) {
                            WidgetGridFeatureView(
                                store: gridStore,
                                gridDimensions: canvasViewStore.gridDimensions.map {
                                    ($0.totalCols, $0.totalRows, $0.photoCols, $0.photoRows)
                                }
                            )
                        }
                        .frame(height: 280)
                        .allowsHitTesting(false)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("輸出尺寸")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            OutputFormatPicker(store: canvasOutputStore)
                        }
                    }
                    .padding()
                }
                .navigationTitle("輸出預覽")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("關閉") {
                            showOutputSheet = false
                        }
                    }
                }
            }
        }
    }
}
