// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "swiftui-review",
    targets: [
        .target(name: "ReviewCore", path: "Sources/ReviewCore"),
        .executableTarget(name: "swiftui-review", dependencies: ["ReviewCore"], path: "Sources/swiftui-review"),
        .testTarget(name: "ReviewCoreTests", dependencies: ["ReviewCore"], path: "Tests/ReviewCoreTests"),
    ]
)
