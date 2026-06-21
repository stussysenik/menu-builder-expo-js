// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MenuCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "MenuCore", targets: ["MenuCore"]),
    ],
    targets: [
        .target(name: "MenuCore"),
        .testTarget(name: "MenuCoreTests", dependencies: ["MenuCore"]),
    ]
)
