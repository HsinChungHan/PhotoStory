//
//  ReorderWidgetsUseCase.swift
//  PhotoStoryWidgetEditor
//
//  控制欄內調整順序
//

import Foundation
import PhotoStoryWidgetGrid

public struct ReorderWidgetsOutput: Equatable, Sendable {
    public let reorderedWidgets: [Widget]

    public init(reorderedWidgets: [Widget]) {
        self.reorderedWidgets = reorderedWidgets
    }
}

struct ReorderWidgetsUseCase: Sendable {

    func execute(
        widgets: [Widget],
        fromIndex: Int,
        toIndex: Int
    ) -> ReorderWidgetsOutput {
        guard fromIndex != toIndex,
              fromIndex >= 0, fromIndex < widgets.count,
              toIndex >= 0, toIndex < widgets.count else {
            return ReorderWidgetsOutput(reorderedWidgets: widgets)
        }

        var reordered = widgets
        let item = reordered.remove(at: fromIndex)
        reordered.insert(item, at: toIndex)

        for (idx, _) in reordered.enumerated() {
            reordered[idx].addOrder = idx
            reordered[idx].priority = reordered[idx].calculatePriority(addOrder: idx)
        }

        return ReorderWidgetsOutput(reorderedWidgets: reordered)
    }
}
