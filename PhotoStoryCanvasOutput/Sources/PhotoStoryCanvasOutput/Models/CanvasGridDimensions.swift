import Foundation

/// Grid 維度（依 PRD 5.2 對照表）
public struct CanvasGridDimensions: Equatable {
    public let totalCols: Int
    public let totalRows: Int
    public let photoCols: Int
    public let photoRows: Int

    public init(totalCols: Int, totalRows: Int, photoCols: Int, photoRows: Int) {
        self.totalCols = totalCols
        self.totalRows = totalRows
        self.photoCols = photoCols
        self.photoRows = photoRows
    }

    public static func dimensions(
        canvasOrientation: CanvasOrientation,
        photoOrientation: PhotoOrientation
    ) -> CanvasGridDimensions {
        switch (canvasOrientation, photoOrientation) {
        case (.vertical, .horizontal):
            return CanvasGridDimensions(totalCols: 6, totalRows: 6, photoCols: 6, photoRows: 4)
        case (.vertical, .vertical):
            return CanvasGridDimensions(totalCols: 6, totalRows: 8, photoCols: 6, photoRows: 6)
        case (.horizontal, .horizontal):
            return CanvasGridDimensions(totalCols: 6, totalRows: 4, photoCols: 6, photoRows: 4)
        case (.horizontal, .vertical):
            return CanvasGridDimensions(totalCols: 6, totalRows: 6, photoCols: 4, photoRows: 6)
        }
    }
}
