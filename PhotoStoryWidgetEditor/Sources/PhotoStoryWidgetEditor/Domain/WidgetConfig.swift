//
//  WidgetConfig.swift
//  PhotoStoryWidgetEditor
//
//  各 Widget 的 config 擴展（可依類型擴充）
//

import Foundation
import PhotoStoryWidgetGrid

/// Widget 編輯用 config（尺寸等可變設定）
public struct WidgetConfig: Equatable, Sendable {
    public var size: WidgetSize?

    public init(size: WidgetSize? = nil) {
        self.size = size
    }
}
