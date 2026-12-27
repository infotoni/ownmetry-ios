// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Ownmetry",
    platforms: [.iOS(.v13)],
    products: [
        .library(name: "Ownmetry", targets: ["Ownmetry"]),
    ],
    targets: [
        .target(name: "Ownmetry", path: "Sources/Ownmetry"),
    ]
)
