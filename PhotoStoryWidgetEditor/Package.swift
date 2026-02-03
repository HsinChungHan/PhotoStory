// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "PhotoStoryWidgetEditor",
    platforms: [
        .iOS(.v16),  // 與 PhotoStoryWidgetGrid 一致（PhotosPicker 需 iOS 16+）
        .macOS(.v12)
    ],
    products: [
        .library(
            name: "PhotoStoryWidgetEditor",
            targets: ["PhotoStoryWidgetEditor"]
        ),
    ],
    dependencies: [
        .package(path: "../PhotoStoryWidgetGrid"),
        .package(url: "https://github.com/pointfreeco/swift-composable-architecture", from: "1.0.0"),
    ],
    targets: [
        .target(
            name: "PhotoStoryWidgetEditor",
            dependencies: [
                "PhotoStoryWidgetGrid",
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
            ]
        ),
        .testTarget(
            name: "PhotoStoryWidgetEditorTests",
            dependencies: [
                "PhotoStoryWidgetEditor",
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
            ]
        ),
    ]
)
