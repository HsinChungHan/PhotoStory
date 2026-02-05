// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "PhotoStoryCanvasOutput",
    platforms: [
        .iOS(.v15),
        .macOS(.v12)
    ],
    products: [
        .library(
            name: "PhotoStoryCanvasOutput",
            targets: ["PhotoStoryCanvasOutput"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/pointfreeco/swift-composable-architecture", from: "1.0.0"),
    ],
    targets: [
        .target(
            name: "PhotoStoryCanvasOutput",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
            ]
        ),
        .testTarget(
            name: "PhotoStoryCanvasOutputTests",
            dependencies: [
                "PhotoStoryCanvasOutput",
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
            ]
        ),
    ]
)
