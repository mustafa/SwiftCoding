// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SwiftCoding",
    platforms: [
        .iOS(.v12),
        .macOS(.v10_14),
        .tvOS(.v12),
        .watchOS(.v5)
    ],
    products: [
        .library(name: "SwiftCoding", targets: ["SwiftCoding"])
    ],
    targets: [
        .target(name: "SwiftCoding", path: "SwiftCoding")
    ]
)
