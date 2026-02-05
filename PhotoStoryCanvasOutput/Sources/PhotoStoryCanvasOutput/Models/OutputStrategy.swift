import Foundation
import CoreGraphics

/// 輸出邊距（Letterboxing 時使用，相對值 0–1）
public struct OutputEdgeInsets: Equatable {
    public var top: CGFloat
    public var leading: CGFloat
    public var bottom: CGFloat
    public var trailing: CGFloat

    public init(top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat) {
        self.top = top
        self.leading = leading
        self.bottom = bottom
        self.trailing = trailing
    }
}

/// 輸出策略
public enum OutputStrategy: Equatable {
    /// 輸出 aspect = Canvas aspect，直接等比縮放
    case directScale
    /// Canvas 等比縮小置中，多餘區域填白
    case letterboxing(insets: OutputEdgeInsets)
    /// 裁切 Canvas 以填滿輸出框，保留中心區域（cropRect 為正規化座標 0–1）
    case crop(cropRect: CGRect)
}
