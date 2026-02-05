import Foundation
import CoreGraphics

struct ComputeOutputStrategyOutput {
    let strategy: OutputStrategy
}

struct ComputeOutputStrategyUseCase {
    private let aspectTolerance: CGFloat = 0.001

    func execute(
        canvasAspect: CGFloat,
        outputFormat: OutputFormat,
        preferLetterboxing: Bool = true
    ) -> ComputeOutputStrategyOutput {
        let outputAspect = outputFormat.aspectRatio

        if abs(canvasAspect - outputAspect) < aspectTolerance {
            return ComputeOutputStrategyOutput(strategy: .directScale)
        }

        if preferLetterboxing {
            let insets = computeLetterboxingInsets(
                canvasAspect: canvasAspect,
                outputAspect: outputAspect
            )
            return ComputeOutputStrategyOutput(strategy: .letterboxing(insets: insets))
        } else {
            let cropRect = computeCropRect(
                canvasAspect: canvasAspect,
                outputAspect: outputAspect
            )
            return ComputeOutputStrategyOutput(strategy: .crop(cropRect: cropRect))
        }
    }

    private func computeLetterboxingInsets(
        canvasAspect: CGFloat,
        outputAspect: CGFloat
    ) -> OutputEdgeInsets {
        if canvasAspect > outputAspect {
            let verticalInset = (1 - outputAspect / canvasAspect) / 2
            return OutputEdgeInsets(
                top: verticalInset,
                leading: 0,
                bottom: verticalInset,
                trailing: 0
            )
        } else {
            let horizontalInset = (1 - canvasAspect / outputAspect) / 2
            return OutputEdgeInsets(
                top: 0,
                leading: horizontalInset,
                bottom: 0,
                trailing: horizontalInset
            )
        }
    }

    private func computeCropRect(
        canvasAspect: CGFloat,
        outputAspect: CGFloat
    ) -> CGRect {
        if canvasAspect > outputAspect {
            let cropWidth = outputAspect / canvasAspect
            let x = (1 - cropWidth) / 2
            return CGRect(x: x, y: 0, width: cropWidth, height: 1)
        } else {
            let cropHeight = canvasAspect / outputAspect
            let y = (1 - cropHeight) / 2
            return CGRect(x: 0, y: y, width: 1, height: cropHeight)
        }
    }
}
