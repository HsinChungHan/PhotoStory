import ComposableArchitecture
import SwiftUI

/// 照片方向選擇器
public struct PhotoOrientationPicker: View {
    let store: StoreOf<CanvasOutputFeature>

    public init(store: StoreOf<CanvasOutputFeature>) {
        self.store = store
    }

    public var body: some View {
        WithViewStore(store, observe: { $0.canvasConfig.photoOrientation }) { viewStore in
            HStack(spacing: 16) {
                ForEach(PhotoOrientation.allCases, id: \.self) { orientation in
                    orientationButton(orientation: orientation, isSelected: viewStore.state == orientation) {
                        viewStore.send(.selectPhotoOrientation(orientation))
                    }
                }
            }
        }
    }

    private func orientationButton(
        orientation: PhotoOrientation,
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
    private func orientationIcon(_ orientation: PhotoOrientation) -> some View {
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

    private func orientationLabel(_ orientation: PhotoOrientation) -> String {
        switch orientation {
        case .horizontal: return "橫向 (3:2)"
        case .vertical: return "豎向 (2:3)"
        }
    }
}
