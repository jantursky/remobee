// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "RemoBee",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "RemoBeeKit", targets: ["RemoBeeKit"]),
        .executable(name: "RemoBee", targets: ["RemoBee"]),
    ],
    targets: [
        .target(name: "RemoBeeKit"),
        .executableTarget(name: "RemoBee", dependencies: ["RemoBeeKit"]),
        .testTarget(name: "RemoBeeKitTests", dependencies: ["RemoBeeKit"]),
        .testTarget(name: "RemoBeeAppTests", dependencies: ["RemoBee", "RemoBeeKit"]),
    ]
)
