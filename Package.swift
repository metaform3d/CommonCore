// swift-tools-version:6.3
import PackageDescription

// Foundation-free basics shared by LCommon and Jynx: maths, vectors, transforms, colors, JSON,
// random numbers, animation.
// Builds natively and for WebAssembly.
let package = Package(
    name: "CommonCore",
    products: [
        .library(name: "CommonCore", targets: ["CommonCore"]),
    ],
    targets: [
        .target(name: "CommonCore"),
        .testTarget(name: "CommonCoreTests", dependencies: ["CommonCore"]),
    ]
)
