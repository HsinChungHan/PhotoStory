//
//  WidgetGridFeature.swift
//  PhotoStoryWidgetGrid
//
//  TCA Feature：State / Action / Reducer（02_feature_and_usecase.md, 01_feature_state_action.md）
//

import Foundation
import CoreGraphics
import ComposableArchitecture

// MARK: - Feature

public struct WidgetGridFeature: Reducer {
    
    // MARK: - State
    
    public struct State: Equatable {
        public var widgets: [Widget]
        public var dragState: DragState
        public var layoutState: LayoutState
        public var gridSize: CGSize?
        
        public init(
            widgets: [Widget] = [],
            dragState: DragState = .initial,
            layoutState: LayoutState = .empty,
            gridSize: CGSize? = nil
        ) {
            self.widgets = widgets
            self.dragState = dragState
            self.layoutState = layoutState
            self.gridSize = gridSize
        }
    }
    
    // MARK: - Action
    
    public enum Action: Equatable, Sendable {
        case placeWidget(Widget, GridPosition)
        case removeWidget(Widget)
        case dragStarted(Widget)
        case dragMoved(GridPosition)
        case dragEnded(GridPosition)
        case layoutChanged([Widget])
        case updateSize(widgetId: String, WidgetSize)
        case updateWidgetContent(widgetId: String, WidgetContent)
        case hideWidget(Widget)
        case showWidget(Widget)
        case gridSizeChanged(CGSize)
    }
    
    // MARK: - Dependencies
    
    private let placeUseCase = PlaceWidgetUseCase()
    private let removeUseCase = RemoveWidgetUseCase()
    private let canPlaceUseCase = CanPlaceWidgetUseCase()
    private let layoutUseCase = LayoutWidgetsUseCase()
    private let swapUseCase = SwapWidgetUseCase()
    
    public init() {}
    
    // MARK: - Body
    
    public var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case let .placeWidget(widget, position):
                let output = placeUseCase.execute(widget: widget, position: position, currentLayout: state.layoutState)
                if let newLayout = output.updatedLayout {
                    state.layoutState = newLayout
                    state.widgets = newLayout.placedWidgets + newLayout.overflowWidgets
                }
                return .none
                
            case let .removeWidget(widget):
                let output = removeUseCase.execute(widget: widget, currentLayout: state.layoutState)
                state.layoutState = output.updatedLayout
                state.widgets = output.updatedLayout.placedWidgets + output.updatedLayout.overflowWidgets
                return .none
                
            case let .dragStarted(widget):
                // 從 layoutState 取得最新 widget（含正確 position），避免 swap 後使用舊位置
                let resolvedWidget = state.layoutState.placedWidgets.first { $0.id == widget.id } ?? widget
                WidgetGridLogger.logDragStarted(widget: resolvedWidget)
                state.dragState.isDragging = true
                state.dragState.draggingWidget = resolvedWidget
                state.dragState.showGrid = true
                state.dragState.previewPosition = resolvedWidget.position
                return .none
                
            case let .dragMoved(position):
                guard let widget = state.dragState.draggingWidget else { return .none }
                let canPlace = canPlaceUseCase.execute(
                    widget: widget,
                    position: position,
                    currentLayout: state.layoutState,
                    excludingWidgetId: widget.id
                ).canPlace
                let canSwap = swapUseCase.canSwap(dragging: widget, dropPosition: position, currentLayout: state.layoutState)
                state.dragState.previewPosition = position
                state.dragState.isValidPosition = canPlace || canSwap
                // 碰到其他 widget 時 log（檢查整個 footprint 重疊，大 widget 才能偵測到小 widget）
                if let touched = state.layoutState.widget(overlappingPosition: position, size: widget.size, excludingWidgetId: widget.id) {
                    if touched.id != state.dragState.lastTouchedWidgetId {
                        WidgetGridLogger.logDragTouching(dragging: widget, touched: touched, position: position)
                        state.dragState.lastTouchedWidgetId = touched.id
                    }
                } else {
                    state.dragState.lastTouchedWidgetId = nil
                }
                return .none
                
            case let .dragEnded(position):
                defer {
                    state.dragState = .initial
                }
                guard let widget = state.dragState.draggingWidget, state.dragState.isValidPosition else {
                    return .none
                }
                // 放開時 log 碰到的 widget（檢查整個 footprint 重疊）
                if let touched = state.layoutState.widget(overlappingPosition: position, size: widget.size, excludingWidgetId: widget.id) {
                    WidgetGridLogger.logDragTouching(dragging: widget, touched: touched, position: position)
                }
                // 優先兩者互換，否則一般放置
                let swapOutput = swapUseCase.execute(dragging: widget, dropPosition: position, currentLayout: state.layoutState)
                if swapOutput.swapped, let newLayout = swapOutput.updatedLayout {
                    state.layoutState = newLayout
                    state.widgets = newLayout.placedWidgets + newLayout.overflowWidgets
                    return .none
                }
                WidgetGridLogger.logPlace(widget: widget, position: position)
                let placeOutput = placeUseCase.execute(widget: widget, position: position, currentLayout: state.layoutState)
                if let newLayout = placeOutput.updatedLayout {
                    state.layoutState = newLayout
                    state.widgets = newLayout.placedWidgets + newLayout.overflowWidgets
                }
                return .none
                
            case let .layoutChanged(widgets):
                let preserveLayout = state.layoutState.placedWidgets.isEmpty ? nil : state.layoutState
                let output = layoutUseCase.execute(widgets: widgets, preserveLayout: preserveLayout)
                state.layoutState = output.layoutState
                state.widgets = output.placedWidgets + output.overflowWidgets
                return .none
                
            case let .updateSize(widgetId, newSize):
                guard let index = state.widgets.firstIndex(where: { $0.id == widgetId }) else {
                    return .none
                }
                var list = state.widgets
                guard list[index].type.availableSizes.contains(newSize) else {
                    return .none
                }
                list[index].size = newSize
                let output = layoutUseCase.execute(widgets: list)
                state.layoutState = output.layoutState
                state.widgets = output.placedWidgets + output.overflowWidgets
                return .none

            case let .updateWidgetContent(widgetId, content):
                guard let index = state.widgets.firstIndex(where: { $0.id == widgetId }) else {
                    return .none
                }
                state.widgets[index].content = content
                if let placedIndex = state.layoutState.placedWidgets.firstIndex(where: { $0.id == widgetId }) {
                    state.layoutState.placedWidgets[placedIndex].content = content
                }
                return .none
                
            case let .hideWidget(widget):
                guard let index = state.widgets.firstIndex(where: { $0.id == widget.id }) else {
                    return .none
                }
                var list = state.widgets
                list[index].enabled = false
                list[index].position = nil
                let output = layoutUseCase.execute(widgets: list)
                let disabled = list.filter { !$0.enabled }
                state.layoutState = output.layoutState
                state.widgets = output.placedWidgets + output.overflowWidgets + disabled
                return .none
                
            case let .showWidget(widget):
                guard let index = state.widgets.firstIndex(where: { $0.id == widget.id }) else {
                    return .none
                }
                var list = state.widgets
                list[index].enabled = true
                let output = layoutUseCase.execute(widgets: list)
                let disabled = list.filter { !$0.enabled }
                state.layoutState = output.layoutState
                state.widgets = output.placedWidgets + output.overflowWidgets + disabled
                return .none

            case let .gridSizeChanged(size):
                state.gridSize = size
                return .none
            }
        }
    }
}
