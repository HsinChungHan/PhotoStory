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
        formatter.dateFormat = "yyyy-MM-dd (EEE) HH:mm"
        return formatter.string(from: date)
    }
    
    var body: some View {
        Text("📅 \(formattedText)")
            .font(.system(size: 12, weight: .regular))
            .lineLimit(1)
            .truncationMode(.tail)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(6)
    }
}
