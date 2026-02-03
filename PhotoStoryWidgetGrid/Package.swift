// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "PhotoStoryWidgetGrid",
    platforms: [
        .iOS(.v16),  // PhotosPicker 需 iOS 16+
        .macOS(.v12)
    ],
    products: [
        .library(
            name: "PhotoStoryWidgetGrid",
            targets: ["PhotoStoryWidgetGrid"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/pointfreeco/swift-composable-architecture", from: "1.0.0"),
    ],
    targets: [
        .target(
            name: "PhotoStoryWidgetGrid",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
            ]
        ),
        .testTarget(
            name: "PhotoStoryWidgetGridTests",
            dependencies: [
                "PhotoStoryWidgetGrid",
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
            ]
        ),
    ]
)
