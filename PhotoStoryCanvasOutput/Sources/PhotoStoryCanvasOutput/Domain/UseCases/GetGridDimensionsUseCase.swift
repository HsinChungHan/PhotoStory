import Foundation

struct GetGridDimensionsOutput {
    let dimensions: CanvasGridDimensions
}

struct GetGridDimensionsUseCase {
    func execute(
        canvasOrientation: CanvasOrientation,
        photoOrientation: PhotoOrientation
    ) -> GetGridDimensionsOutput {
        let dimensions = CanvasGridDimensions.dimensions(
            canvasOrientation: canvasOrientation,
            photoOrientation: photoOrientation
        )
        return GetGridDimensionsOutput(dimensions: dimensions)
    }
}
