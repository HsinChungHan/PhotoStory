import ComposableArchitecture
import SwiftUI

/// 輸出前預覽（依 outputStrategy 顯示 letterboxing 或 crop 效果）
/// 需傳入 canvasContent 以真實呈現 Widget Grid 主畫布
public struct OutputPreviewView<CanvasContent: View>: View {
    let store: StoreOf<CanvasOutputFeature>
    let canvasContent: () -> CanvasContent

    public init(
        store: StoreOf<CanvasOutputFeature>,
        @ViewBuilder canvasContent: @escaping () -> CanvasContent
    ) {
        self.store = store
        self.canvasContent = canvasContent
    }

    public var body: some View {
        WithViewStore(store, observe: { $0 }) { viewStore in
            GeometryReader { geo in
                let canvasAspect = viewStore.canvasConfig.canvasOrientation.aspectRatio
                // 預覽依用戶選擇的輸出比例呈現；未選擇時用 canvas 比例
                let previewAspect = viewStore.selectedOutputFormat?.aspectRatio ?? canvasAspect
                ZStack {
                    previewContent(
                        canvasAspect: canvasAspect,
                        outputAspect: previewAspect,
                        outputStrategy: viewStore.outputStrategy,
                        size: geo.size
                    )
                }
                .aspectRatio(previewAspect, contentMode: .fit)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    @ViewBuilder
    private func previewContent(
        canvasAspect: CGFloat,
        outputAspect: CGFloat,
        outputStrategy: OutputStrategy?,
        size: CGSize
    ) -> some View {
        // 計算 fit 後的實際預覽尺寸
        let fittedSize: CGSize = {
            let w = size.width
            let h = size.height
            if w / h > outputAspect {
                return CGSize(width: h * outputAspect, height: h)
            } else {
                return CGSize(width: w, height: w / outputAspect)
            }
        }()
        let canvas = canvasContent()
            .aspectRatio(canvasAspect, contentMode: .fit)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        if let strategy = outputStrategy {
            switch strategy {
            case .directScale:
                canvas

            case let .letterboxing(insets):
                ZStack {
                    Color.white
                    canvas
                        .padding(EdgeInsets(
                            top: fittedSize.height * insets.top,
                            leading: fittedSize.width * insets.leading,
                            bottom: fittedSize.height * insets.bottom,
                            trailing: fittedSize.width * insets.trailing
                        ))
                }
                .overlay(
                    Rectangle()
                        .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                )

            case let .crop(cropRect):
                canvas
                    .overlay(
                        cropOverlay(cropRect: cropRect)
                    )
            }
        } else {
            canvas
        }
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
