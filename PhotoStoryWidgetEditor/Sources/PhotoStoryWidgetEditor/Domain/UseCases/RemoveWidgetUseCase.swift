//
//  RemoveWidgetUseCase.swift
//  PhotoStoryWidgetEditor
//
//  移除 Widget
//

import Foundation
import PhotoStoryWidgetGrid

public struct RemoveWidgetOutput: Equatable, Sendable {
    public let updatedWidgets: [Widget]

    public init(updatedWidgets: [Widget]) {
        self.updatedWidgets = updatedWidgets
    }
}

struct RemoveWidgetUseCase: Sendable {

    func execute(
        widgetId: String,
        currentWidgets: [Widget]
    ) -> RemoveWidgetOutput {
        let updated = currentWidgets.filter { $0.id != widgetId }
        return RemoveWidgetOutput(updatedWidgets: updated)
    }
}
