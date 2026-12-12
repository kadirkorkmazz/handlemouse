// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "HandleMouse",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "HandleMouseCore"),
        .executableTarget(name: "HandleMouse", dependencies: ["HandleMouseCore"]),
        .testTarget(name: "HandleMouseCoreTests", dependencies: ["HandleMouseCore"]),
    ]
)
