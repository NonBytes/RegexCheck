// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "RegexCheck",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "RegexCheck", targets: ["RegexCheck"])
    ],
    targets: [
        .executableTarget(
            name: "RegexCheck",
            path: "Sources/RegexCheck"
        )
    ]
)
