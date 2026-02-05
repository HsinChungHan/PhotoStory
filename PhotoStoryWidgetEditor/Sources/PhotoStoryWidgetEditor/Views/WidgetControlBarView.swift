//
//  WidgetControlBarView.swift
//  PhotoStoryWidgetEditor
//
//  Widget 控制欄主入口
//

import SwiftUI
import ComposableArchitecture
import PhotoStoryWidgetGrid

public struct WidgetControlBarView: View {
    public let store: StoreOf<WidgetEditorFeature>
    public let gridStore: StoreOf<WidgetGridFeature>?

    public init(store: StoreOf<WidgetEditorFeature>, gridStore: StoreOf<WidgetGridFeature>? = nil) {
        self.store = store
        self.gridStore = gridStore
    }

    public var body: some View {
        WithViewStore(store, observe: { $0 }) { viewStore in
            VStack(alignment: .leading, spacing: 12) {
                headerView(viewStore: viewStore)
                widgetListView(viewStore: viewStore)
            }
            .padding()
            .background(Color(.systemBackground))
            .sheet(isPresented: viewStore.binding(
                get: \.showAddMenu,
                send: .dismissAddMenu
            )) {
                AddWidgetMenuView(store: store)
            }
            .sheet(isPresented: viewStore.binding(
                get: { $0.selectedWidgetId != nil },
                send: .selectWidgetForEdit(nil)
            ), onDismiss: {
                store.send(.selectWidgetForEdit(nil))
            }) {
                WidgetEditView(store: store, gridStore: gridStore)
            }
        }
    }

    private func headerView(viewStore: ViewStore<WidgetEditorFeature.State, WidgetEditorFeature.Action>) -> some View {
        HStack {
            spaceStatusView(used: viewStore.usedCells, total: viewStore.totalCells)
            Spacer()
            Button("+ 添加") {
                viewStore.send(.addWidgetTapped)
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private func spaceStatusView(used: Int, total: Int) -> some View {
        let status: (String, Color) = {
            let ratio = total > 0 ? Double(used) / Double(total) : 0
            if ratio >= 1 { return ("🔴", .red) }
            if ratio >= 0.75 { return ("🟡", .orange) }
            return ("🟢", .green)
        }()
        return HStack(spacing: 4) {
            Text("已使用 \(used)/\(total) 格")
                .font(.subheadline)
            Text(status.0)
        }
    }

    private func widgetListView(viewStore: ViewStore<WidgetEditorFeature.State, WidgetEditorFeature.Action>) -> some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(Array(viewStore.widgets.enumerated()), id: \.element.id) { index, widget in
                    WidgetListItemView(
                        widget: widget,
                        onToggleVisibility: { viewStore.send(.toggleWidgetVisibility(widget.id)) },
                        onRemove: { viewStore.send(.removeWidget(widget.id)) },
                        onSelect: { viewStore.send(.selectWidgetForEdit(widget.id)) }
                    )
                }
            }
        }
    }
}
