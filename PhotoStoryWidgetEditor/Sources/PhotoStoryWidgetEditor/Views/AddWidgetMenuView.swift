//
//  AddWidgetMenuView.swift
//  PhotoStoryWidgetEditor
//
//  添加 Widget 選單
//

import SwiftUI
import ComposableArchitecture
import PhotoStoryWidgetGrid

public struct AddWidgetMenuView: View {
    public let store: StoreOf<WidgetEditorFeature>

    public init(store: StoreOf<WidgetEditorFeature>) {
        self.store = store
    }

    public var body: some View {
        NavigationView {
            WithViewStore(store, observe: { $0 }) { viewStore in
                List {
                    if let error = viewStore.addWidgetError {
                        Section {
                            Text(error)
                                .foregroundColor(.red)
                        }
                    }
                    ForEach(WidgetType.allCases, id: \.self) { type in
                        Button {
                            viewStore.send(.addWidget(type))
                        } label: {
                            AddWidgetRowView(type: type)
                        }
                    }
                }
                .navigationTitle("添加 Widget")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("關閉") {
                            viewStore.send(.dismissAddMenu)
                        }
                    }
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}

private struct AddWidgetRowView: View {
    let type: WidgetType

    var body: some View {
        HStack(spacing: 16) {
            iconView
            VStack(alignment: .leading, spacing: 4) {
                Text(type.displayName)
                    .font(.headline)
                Text(typeDescription)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding(.vertical, 8)
    }

    private var iconView: some View {
        Group {
            switch type {
            case .colorPalette: Image(systemName: "paintpalette.fill")
            case .location: Image(systemName: "location.fill")
            case .datetime: Image(systemName: "calendar")
            case .camera: Image(systemName: "camera.fill")
            case .story: Image(systemName: "text.quote")
            case .weather: Image(systemName: "cloud.sun.fill")
            case .divider: Image(systemName: "minus")
            case .photo: Image(systemName: "photo.on.rectangle.angled")
            }
        }
        .font(.title2)
        .foregroundColor(.accentColor)
        .frame(width: 44, height: 44)
        .background(Color.accentColor.opacity(0.15))
        .cornerRadius(8)
    }

    private var typeDescription: String {
        switch type {
        case .colorPalette: return "從照片提取主要色彩"
        case .location: return "顯示拍攝時的地理位置"
        case .datetime: return "顯示照片拍攝日期時間"
        case .camera: return "相機型號、鏡頭、參數"
        case .story: return "自訂文字描述"
        case .weather: return "根據時間地點顯示天氣"
        case .divider: return "視覺分隔元素"
        case .photo: return "從相簿選擇照片（4×6 / 6×4）"
        }
    }
}
