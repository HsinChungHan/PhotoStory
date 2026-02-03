//
//  Widget.swift
//  PhotoStoryWidgetGrid
//
//  Domain Model: Widget 資料結構
//

import Foundation

public struct Widget: Identifiable, Equatable, Sendable {
    public var id: String
    public var type: WidgetType
    public var size: WidgetSize
    public var position: GridPosition?
    public var enabled: Bool
    public var addOrder: Int?
    public var priority: Int?
    public var content: WidgetContent?
    
    public init(
        id: String? = nil,
        type: WidgetType,
        size: WidgetSize? = nil,
        position: GridPosition? = nil,
        enabled: Bool = true,
        addOrder: Int? = nil,
        priority: Int? = nil,
        content: WidgetContent? = nil
    ) {
        self.id = id ?? UUID().uuidString
        self.type = type
        self.size = size ?? type.availableSizes.first ?? .medium
        self.position = position
        self.enabled = enabled
        self.addOrder = addOrder
        self.priority = priority
        self.content = content ?? WidgetContent.sample(for: type)
    }
    
    /// 依加入順序與類型計算優先級（數字越大越優先）
    public func calculatePriority(addOrder: Int) -> Int {
        let typeOrder: Int = {
            switch type {
            case .story: return 100
            case .photo: return 95
            case .colorPalette: return 90
            case .camera: return 80
            case .location: return 70
            case .weather: return 60
            case .datetime: return 50
            case .divider: return 40
            }
        }()
        return typeOrder - addOrder
    }
}
