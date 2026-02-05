import ComposableArchitecture
import SwiftUI

/// Canvas 方向選擇器
public struct CanvasOrientationPicker: View {
    let store: StoreOf<CanvasOutputFeature>

    public init(store: StoreOf<CanvasOutputFeature>) {
        self.store = store
    }

    public var body: some View {
        WithViewStore(store, observe: { $0.canvasConfig.canvasOrientation }) { viewStore in
            HStack(spacing: 16) {
                ForEach(CanvasOrientation.allCases, id: \.self) { orientation in
                    orientationButton(orientation: orientation, isSelected: viewStore.state == orientation) {
                        viewStore.send(.selectCanvasOrientation(orientation))
                    }
                }
            }
        }
    }

    private func orientationButton(
        orientation: CanvasOrientation,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                orientationIcon(orientation)
                Text(orientationLabel(orientation))
                    .font(.caption)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? Color.accentColor.opacity(0.2) : Color.clear)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.accentColor : Color.gray.opacity(0.3), lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func orientationIcon(_ orientation: CanvasOrientation) -> some View {
        let size: CGFloat = 40
        if orientation == .horizontal {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.6))
                .frame(width: size * 1.5, height: size)
        } else {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.6))
                .frame(width: size, height: size * 1.5)
        }
    }

    private func orientationLabel(_ orientation: CanvasOrientation) -> String {
        switch orientation {
        case .horizontal: return "橫向"
        case .vertical: return "豎向"
        }
    }
}
