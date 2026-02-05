//
//  WidgetEditorFeature.swift
//  PhotoStoryWidgetEditor
//
//  TCA Feature：Widget 編輯器 State / Action / Reducer
//

import Foundation
import ComposableArchitecture
import PhotoStoryWidgetGrid

// MARK: - Error Types (Equatable for Action)

public enum AddWidgetError: Error, Equatable {
    case spaceInsufficient
}

public enum UpdateConfigError: Error, Equatable {
    case widgetNotFound
    case spaceInsufficient
}

// MARK: - Feature

public struct WidgetEditorFeature: Reducer {

    // MARK: - State

    public struct State: Equatable {
        public var widgets: [Widget]
        public var showAddMenu: Bool
        public var selectedWidgetId: String?
        public var usedCells: Int
        public var totalCells: Int
        public var addWidgetError: String?
        public var updateWidgetError: String?
        public var reorderState: ReorderState?

        public struct ReorderState: Equatable {
            public let widgetId: String
            public let fromIndex: Int
            public var previewIndex: Int?

            public init(widgetId: String, fromIndex: Int, previewIndex: Int? = nil) {
                self.widgetId = widgetId
                self.fromIndex = fromIndex
                self.previewIndex = previewIndex
            }
        }

        public init(
            widgets: [Widget] = [],
            showAddMenu: Bool = false,
            selectedWidgetId: String? = nil,
            usedCells: Int = 0,
            totalCells: Int = LayoutState.totalCells,
            addWidgetError: String? = nil,
            updateWidgetError: String? = nil,
            reorderState: ReorderState? = nil
        ) {
            self.widgets = widgets
            self.showAddMenu = showAddMenu
            self.selectedWidgetId = selectedWidgetId
            self.usedCells = usedCells
            self.totalCells = totalCells
            self.addWidgetError = addWidgetError
            self.updateWidgetError = updateWidgetError
            self.reorderState = reorderState
        }
    }

    // MARK: - Action

    public enum Action: Equatable, Sendable {
        case addWidgetTapped
        case dismissAddMenu
        case addWidget(WidgetType)
        case addWidgetResponse(Result<AddWidgetOutput, AddWidgetError>)
        case selectWidgetForEdit(String?)
        case updateWidgetConfig(String, WidgetConfig?, WidgetStyle?)
        case updateWidgetContent(String, WidgetContent)
        case updateWidgetConfigResponse(Result<UpdateWidgetConfigOutput, UpdateConfigError>)
        case reorderWidgets(from: Int, to: Int)
        case reorderStarted(String)
        case reorderEnded(from: Int, to: Int)
        case toggleWidgetVisibility(String)
        case removeWidget(String)
        case widgetsChanged([Widget])
    }

    // MARK: - Dependencies

    private let addWidgetUseCase = AddWidgetUseCase()
    private let reorderUseCase = ReorderWidgetsUseCase()
    private let updateConfigUseCase = UpdateWidgetConfigUseCase()
    private let toggleVisibilityUseCase = ToggleWidgetVisibilityUseCase()
    private let removeWidgetUseCase = RemoveWidgetUseCase()
    private let layoutUseCase = LayoutWidgetsUseCase()

    public init() {}

    // MARK: - Body

    public var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .addWidgetTapped:
                state.showAddMenu = true
                state.addWidgetError = nil
                return .none

            case .dismissAddMenu:
                state.showAddMenu = false
                state.addWidgetError = nil
                return .none

            case let .addWidget(type):
                let output = addWidgetUseCase.execute(
                    widgetType: type,
                    currentWidgets: state.widgets,
                    layoutUseCase: layoutUseCase
                )
                if output.success, let newWidget = output.newWidget {
                    state.widgets.append(newWidget)
                    state.showAddMenu = false
                    state.addWidgetError = nil
                    let layoutOutput = layoutUseCase.execute(widgets: state.widgets)
                    state.usedCells = layoutOutput.layoutState.usedCells
                } else {
                    state.addWidgetError = output.errorMessage ?? "無法添加 Widget"
                }
                return .none

            case .addWidgetResponse:
                return .none

            case let .selectWidgetForEdit(widgetId):
                state.selectedWidgetId = widgetId
                return .none

            case let .updateWidgetConfig(widgetId, config, _):
                let output = updateConfigUseCase.execute(
                    widgetId: widgetId,
                    config: config,
                    style: nil,
                    currentWidgets: state.widgets
                )
                if output.success, let updated = output.updatedWidget {
                    if let idx = state.widgets.firstIndex(where: { $0.id == widgetId }) {
                        state.widgets[idx] = updated
                    }
                    state.updateWidgetError = nil
                    let layoutOutput = layoutUseCase.execute(widgets: state.widgets)
                    state.usedCells = layoutOutput.layoutState.usedCells
                } else {
                    state.updateWidgetError = output.errorMessage
                }
                return .none

            case .updateWidgetConfigResponse:
                return .none

            case let .updateWidgetContent(widgetId, content):
                guard let idx = state.widgets.firstIndex(where: { $0.id == widgetId }) else {
                    return .none
                }
                state.widgets[idx].content = content
                let layoutOutput = layoutUseCase.execute(widgets: state.widgets)
                state.usedCells = layoutOutput.layoutState.usedCells
                return .none

            case let .reorderWidgets(from, to):
                let output = reorderUseCase.execute(
                    widgets: state.widgets,
                    fromIndex: from,
                    toIndex: to
                )
                state.widgets = output.reorderedWidgets
                state.reorderState = nil
                let layoutOutput = layoutUseCase.execute(widgets: state.widgets)
                state.usedCells = layoutOutput.layoutState.usedCells
                return .none

            case let .reorderStarted(widgetId):
                if let idx = state.widgets.firstIndex(where: { $0.id == widgetId }) {
                    state.reorderState = .init(widgetId: widgetId, fromIndex: idx)
                }
                return .none

            case let .reorderEnded(from, to):
                let output = reorderUseCase.execute(
                    widgets: state.widgets,
                    fromIndex: from,
                    toIndex: to
                )
                state.widgets = output.reorderedWidgets
                state.reorderState = nil
                let layoutOutput = layoutUseCase.execute(widgets: state.widgets)
                state.usedCells = layoutOutput.layoutState.usedCells
                return .none

            case let .toggleWidgetVisibility(widgetId):
                let output = toggleVisibilityUseCase.execute(
                    widgetId: widgetId,
                    currentWidgets: state.widgets
                )
                if let idx = state.widgets.firstIndex(where: { $0.id == widgetId }) {
                    state.widgets[idx] = output.updatedWidget
                }
                let layoutOutput = layoutUseCase.execute(widgets: state.widgets)
                state.usedCells = layoutOutput.layoutState.usedCells
                return .none

            case let .removeWidget(widgetId):
                let output = removeWidgetUseCase.execute(
                    widgetId: widgetId,
                    currentWidgets: state.widgets
                )
                state.widgets = output.updatedWidgets
                state.selectedWidgetId = state.selectedWidgetId == widgetId ? nil : state.selectedWidgetId
                let layoutOutput = layoutUseCase.execute(widgets: state.widgets)
                state.usedCells = layoutOutput.layoutState.usedCells
                return .none

            case let .widgetsChanged(widgets):
                state.widgets = widgets
                let layoutOutput = layoutUseCase.execute(widgets: widgets)
                state.usedCells = layoutOutput.layoutState.usedCells
                return .none
            }
        }
    }
}
