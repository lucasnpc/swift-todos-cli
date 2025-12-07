// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TodosCLI",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "TodosCLI",
            targets: ["TodosCLI"]
        )
    ],
    targets: [
        .executableTarget(
            name: "TodosCLI",
            path: "Sources"
        ),
        .testTarget(
            name: "TodosCLITests",
            dependencies: ["TodosCLI"],
            path: "Tests"
        )
    ]
)
