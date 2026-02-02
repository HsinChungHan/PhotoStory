//
//  AddWidgetUseCase.swift
//  PhotoStoryWidgetEditor
//
//  添加 Widget：檢查空間、建立新 Widget
//

import Foundation
import PhotoStoryWidgetGrid

public struct AddWidgetOutput: Equatable, Sendable {
    public let success: Bool
    public let newWidget: Widget?
    public let errorMessage: String?

    public init(success: Bool, newWidget: Widget? = nil, errorMessage: String? = nil) {
        self.success = success
        self.newWidget = newWidget
        self.errorMessage = errorMessage
    }
}

struct AddWidgetUseCase: Sendable {

    func execute(
        widgetType: WidgetType,
        currentWidgets: [Widget],
        layoutUseCase: LayoutWidgetsUseCase
    ) -> AddWidgetOutput {
        let defaultSize = widgetType.availableSizes.first ?? .medium
        let newWidget = Widget(
            type: widgetType,
            size: defaultSize,
            addOrder: currentWidgets.count,
            priority: nil
        )

        var testWidgets = currentWidgets + [newWidget]
        let output = layoutUseCase.execute(widgets: testWidgets)

        let hasOverflow = !output.overflowWidgets.isEmpty
        if hasOverflow {
            return AddWidgetOutput(
                success: false,
                errorMessage: "空間不足，請先縮小或移除部分 Widget"
            )
        }

        var placed = newWidget
        placed.addOrder = currentWidgets.count
        placed.priority = placed.calculatePriority(addOrder: currentWidgets.count)
        if let pos = output.placedWidgets.first(where: { $0.id == newWidget.id })?.position {
            placed.position = pos
        }

        return AddWidgetOutput(success: true, newWidget: placed)
    }
}
