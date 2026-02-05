import ComposableArchitecture
import SwiftUI

/// 輸出尺寸選擇器
public struct OutputFormatPicker: View {
    let store: StoreOf<CanvasOutputFeature>

    public init(store: StoreOf<CanvasOutputFeature>) {
        self.store = store
    }

    public var body: some View {
        WithViewStore(store, observe: { $0.selectedOutputFormat }) { viewStore in
            LazyVGrid(columns: [
                GridItem(.adaptive(minimum: 80), spacing: 12),
            ], spacing: 12) {
                ForEach(OutputFormat.allCases, id: \.self) { format in
                    formatButton(format: format, isSelected: viewStore.state == format) {
                        viewStore.send(.selectOutputFormat(format))
                    }
                }
            }
        }
    }

    private func formatButton(
        format: OutputFormat,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(formatLabel(format))
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
                Text(formatAspectLabel(format))
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .padding(.horizontal, 8)
            .background(isSelected ? Color.accentColor.opacity(0.2) : Color.clear)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.accentColor : Color.gray.opacity(0.3), lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
    }

    private func formatLabel(_ format: OutputFormat) -> String {
        let dims = format.dimensionsInch
        let wStr: String
        if abs(dims.width - 4.5) < 0.01 {
            wStr = "4.5"
        } else {
            wStr = String(Int(dims.width))
        }
        return "\(wStr)×\(Int(dims.height))"
    }

    private func formatAspectLabel(_ format: OutputFormat) -> String {
        let ratio = format.aspectRatio
        if abs(ratio - 2.0/3.0) < 0.01 { return "2:3" }
        if abs(ratio - 3.0/2.0) < 0.01 { return "3:2" }
        if abs(ratio - 3.0/5.0) < 0.01 { return "3:5" }
        if abs(ratio - 3.0/4.0) < 0.01 { return "3:4" }
        if abs(ratio - 5.0/7.0) < 0.01 { return "5:7" }
        if abs(ratio - 4.0/5.0) < 0.01 { return "4:5" }
        if abs(ratio - 5.0/6.0) < 0.01 { return "5:6" }
        return String(format: "%.2f", ratio)
    }
}
