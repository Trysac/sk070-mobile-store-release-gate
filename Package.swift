// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "store-gate",
    products: [
        .executable(name: "store-gate", targets: ["store-gate"]),
        .library(name: "GateCore", targets: ["GateCore"]),
    ],
    targets: [
        .target(name: "GateCore"),
        .executableTarget(name: "store-gate", dependencies: ["GateCore"]),
        .testTarget(name: "GateCoreTests", dependencies: ["GateCore"]),
    ]
)
