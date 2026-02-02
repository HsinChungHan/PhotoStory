//
//  UpdateWidgetConfigUseCase.swift
//  PhotoStoryWidgetEditor
//
//  更新 Widget config（尺寸、樣式等）
//

import Foundation
import PhotoStoryWidgetGrid

public struct UpdateWidgetConfigOutput: Equatable, Sendable {
    public let success: Bool
    public let updatedWidget: Widget?
    public let errorMessage: String?

    public init(success: Bool, updatedWidget: Widget? = nil, errorMessage: String? = nil) {
        self.success = success
        self.updatedWidget = updatedWidget
        self.errorMessage = errorMessage
    }
}

struct UpdateWidgetConfigUseCase: Sendable {

    private let layoutUseCase = LayoutWidgetsUseCase()

    func execute(
        widgetId: String,
        config: WidgetConfig?,
        style: WidgetStyle?,
        currentWidgets: [Widget]
    ) -> UpdateWidgetConfigOutput {
        guard let index = currentWidgets.firstIndex(where: { $0.id == widgetId }) else {
            return UpdateWidgetConfigOutput(success: false, errorMessage: "找不到 Widget")
        }

        var updated = currentWidgets[index]

        if let newSize = config?.size, updated.type.availableSizes.contains(newSize) {
            updated.size = newSize
        }

        var testWidgets = currentWidgets
        testWidgets[index] = updated
        let output = layoutUseCase.execute(widgets: testWidgets)
        let wouldOverflow = !output.overflowWidgets.isEmpty

        if wouldOverflow {
            return UpdateWidgetConfigOutput(
                success: false,
                errorMessage: "空間不足，無法變更尺寸"
            )
        }

        if let pos = output.placedWidgets.first(where: { $0.id == widgetId })?.position {
            updated.position = pos
        }

        return UpdateWidgetConfigOutput(success: true, updatedWidget: updated)
    }
}
