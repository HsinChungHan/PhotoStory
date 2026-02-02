//
//  AddWidgetUseCaseTests.swift
//  PhotoStoryWidgetEditorTests
//

import XCTest
import PhotoStoryWidgetEditor
import PhotoStoryWidgetGrid
import ComposableArchitecture

final class AddWidgetUseCaseTests: XCTestCase {

    func test_addWidget_viaFeature_whenSpaceAvailable_succeeds() {
        let store = TestStore(initialState: WidgetEditorFeature.State()) {
            WidgetEditorFeature()
        }

        store.send(.addWidget(.location)) { state in
            state.showAddMenu = false
            guard let widget = state.widgets.first else {
                XCTFail("Expected 1 widget")
                return
            }
            state.widgets = [Widget(id: widget.id, type: .location, size: .medium)]
        }
    }
}
