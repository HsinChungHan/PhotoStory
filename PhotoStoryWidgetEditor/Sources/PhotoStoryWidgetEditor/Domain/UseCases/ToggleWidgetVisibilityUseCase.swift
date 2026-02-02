//
//  ToggleWidgetVisibilityUseCase.swift
//  PhotoStoryWidgetEditor
//
//  切換 Widget 顯示/隱藏
//

import Foundation
import PhotoStoryWidgetGrid

public struct ToggleWidgetVisibilityOutput: Equatable, Sendable {
    public let updatedWidget: Widget

    public init(updatedWidget: Widget) {
        self.updatedWidget = updatedWidget
    }
}

struct ToggleWidgetVisibilityUseCase: Sendable {

    func execute(
        widgetId: String,
        currentWidgets: [Widget]
    ) -> ToggleWidgetVisibilityOutput {
        guard let index = currentWidgets.firstIndex(where: { $0.id == widgetId }) else {
            fatalError("Widget not found")
        }

        var widget = currentWidgets[index]
        widget.enabled.toggle()
        widget.position = widget.enabled ? widget.position : nil

        return ToggleWidgetVisibilityOutput(updatedWidget: widget)
    }
}
