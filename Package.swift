// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Quantum",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "Quantum",
            targets: ["Quantum"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "Quantum",
            dependencies: [],
            path: "Quantum",
            resources: [
                .process("MetalRenderer/Shaders/BlochShaders.metal")
            ],
            swiftSettings: [
                .define("TESTING", .when(configuration: .debug))
            ]
        ),
        .testTarget(
            name: "QuantumTests",
            dependencies: ["Quantum"],
            path: "QuantumTests"
        )
    ]
)
