import ComposableArchitecture
import SwiftUI

/// 輸出前預覽（依 outputStrategy 顯示 letterboxing 或 crop 效果）
public struct OutputPreviewView: View {
    let store: StoreOf<CanvasOutputFeature>

    public init(store: StoreOf<CanvasOutputFeature>) {
        self.store = store
    }

    public var body: some View {
        WithViewStore(store, observe: { state in
            (canvasConfig: state.canvasConfig, outputStrategy: state.outputStrategy, gridDimensions: state.gridDimensions)
        }) { viewStore in
            GeometryReader { geo in
                let canvasAspect = viewStore.canvasConfig.canvasOrientation.aspectRatio
                ZStack {
                    previewContent(
                        canvasAspect: canvasAspect,
                        outputStrategy: viewStore.outputStrategy,
                        size: geo.size
                    )
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    @ViewBuilder
    private func previewContent(
        canvasAspect: CGFloat,
        outputStrategy: OutputStrategy?,
        size: CGSize
    ) -> some View {
        let outputAspect = size.width / size.height

        if let strategy = outputStrategy {
            switch strategy {
            case .directScale:
                canvasPlaceholder(aspectRatio: canvasAspect)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

            case let .letterboxing(insets):
                ZStack {
                    Color.white
                    canvasPlaceholder(aspectRatio: canvasAspect)
                        .padding(EdgeInsets(
                            top: size.height * insets.top,
                            leading: size.width * insets.leading,
                            bottom: size.height * insets.bottom,
                            trailing: size.width * insets.trailing
                        ))
                }
                .overlay(
                    Rectangle()
                        .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                )

            case let .crop(cropRect):
                canvasPlaceholder(aspectRatio: canvasAspect)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .overlay(
                        cropOverlay(cropRect: cropRect)
                    )
                _ = outputAspect
            }
        } else {
            canvasPlaceholder(aspectRatio: canvasAspect)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func canvasPlaceholder(aspectRatio: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.gray.opacity(0.3))
            .aspectRatio(aspectRatio, contentMode: .fit)
    }

    private func cropOverlay(cropRect: CGRect) -> some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let cropW = w * cropRect.width
            let cropH = h * cropRect.height
            let cropX = w * cropRect.origin.x
            let cropY = h * cropRect.origin.y

            ZStack(alignment: .topLeading) {
                Rectangle()
                    .fill(Color.black.opacity(0.3))
                    .frame(width: w, height: h)
                Rectangle()
                    .fill(Color.clear)
                    .frame(width: cropW, height: cropH)
                    .overlay(Rectangle().stroke(Color.accentColor, lineWidth: 2))
                    .offset(x: cropX, y: cropY)
            }
        }
        .allowsHitTesting(false)
    }
}
