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
                                canvasAspect: canvasViewStore.selectedOutputFormat?.aspectRatio
                                    ?? canvasViewStore.canvasConfig.canvasOrientation.aspectRatio,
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
                                HStack(spacing: 16) {
                                    outputFormatMenu(canvasViewStore: canvasViewStore)
                                    Button("輸出") {
                                        showOutputSheet = true
                                    }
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

    @ViewBuilder
    private func outputFormatMenu(canvasViewStore: ViewStore<CanvasOutputFeature.State, CanvasOutputFeature.Action>) -> some View {
        Menu {
            ForEach(OutputFormat.allCases, id: \.self) { format in
                Button {
                    canvasViewStore.send(.selectOutputFormat(format))
                } label: {
                    let label = formatLabel(format)
                    let aspect = formatAspectLabel(format)
                    if canvasViewStore.selectedOutputFormat == format {
                        Label("\(label) (\(aspect)) ✓", systemImage: "checkmark")
                    } else {
                        Text("\(label) (\(aspect))")
                    }
                }
            }
        } label: {
            if let format = canvasViewStore.selectedOutputFormat {
                Text("\(formatLabel(format))")
            } else {
                Text("輸出比例")
            }
        }
    }

    private func formatLabel(_ format: OutputFormat) -> String {
        let dims = format.dimensionsInch
        let wStr = abs(dims.width - 4.5) < 0.01 ? "4.5" : String(Int(dims.width))
        return "\(wStr)×\(Int(dims.height))"
    }

    private func formatAspectLabel(_ format: OutputFormat) -> String {
        let ratio = format.aspectRatio
        if abs(ratio - 2.0/3.0) < 0.01 { return "2:3" }
        if abs(ratio - 3.0/2.0) < 0.01 { return "3:2" }
        if abs(ratio - 3.0/5.0) < 0.01 { return "3:5" }
        if abs(ratio - 3.0/4.0) < 0.01 { return "3:4" }
        if abs(ratio - 5.0/7.0) < 0.01 { return "5:7" }
        if abs(ratio - 4.0/5.0) < 0.01 { return "4:5" }
        if abs(ratio - 5.0/6.0) < 0.01 { return "5:6" }
        return String(format: "%.2f", ratio)
    }

    private func gridSection(canvasAspect: CGFloat, gridDimensions: CanvasGridDimensions?) -> some View {
        let dims: (totalCols: Int, totalRows: Int, photoCols: Int, photoRows: Int)? = gridDimensions.map {
            ($0.totalCols, $0.totalRows, $0.photoCols, $0.photoRows)
        }
        // 外層容器依輸出比例；網格用正方形 cell 維持照片 3:2 或 2:3（PRD 5.4）
        return Color.clear
            .aspectRatio(canvasAspect, contentMode: .fit)
            .overlay(
                WidgetGridFeatureView(store: gridStore, gridDimensions: dims)
            )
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
