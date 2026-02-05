import Foundation

/// Canvas 與照片方向設定
public struct CanvasConfig: Equatable {
    public var canvasOrientation: CanvasOrientation
    public var photoOrientation: PhotoOrientation

    public init(
        canvasOrientation: CanvasOrientation,
        photoOrientation: PhotoOrientation
    ) {
        self.canvasOrientation = canvasOrientation
        self.photoOrientation = photoOrientation
    }
}
