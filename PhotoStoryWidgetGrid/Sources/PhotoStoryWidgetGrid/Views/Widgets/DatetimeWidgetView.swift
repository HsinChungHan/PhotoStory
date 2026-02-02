//
//  DatetimeWidgetView.swift
//  PhotoStoryWidgetGrid
//
//  拍攝時間 Widget（PRD-Widget-Datetime）
//

import SwiftUI

struct DatetimeWidgetView: View {
    let widget: Widget
    
    private var date: Date {
        widget.content?.datetime ?? Date()
    }
    
    private var formattedText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        if widget.size == .small {
            formatter.dateFormat = "MM.dd"
        } else if widget.size == .wide4x1 {
            formatter.dateFormat = "yyyy-MM-dd (EEE) HH:mm"
        } else {
            formatter.locale = Locale(identifier: "zh_TW")
            formatter.dateFormat = "yyyy年M月d日 EEE HH:mm"
        }
        return formatter.string(from: date)
    }
    
    var body: some View {
        Text("📅 \(formattedText)")
            .font(.system(size: 12, weight: .regular))
            .lineLimit(widget.size == .wide4x1 ? 1 : (widget.size == .small ? 1 : 2))
            .truncationMode(.tail)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(6)
    }
}
