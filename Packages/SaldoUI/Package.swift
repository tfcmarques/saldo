// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SaldoUI",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "SaldoUI", targets: ["SaldoUI"])
    ],
    targets: [
        .target(name: "SaldoUI"),
        // Every component, working. Run it with `swift run --package-path Packages/SaldoUI Gallery`.
        .executableTarget(name: "Gallery", dependencies: ["SaldoUI"]),
        .testTarget(name: "SaldoUITests", dependencies: ["SaldoUI"]),
    ]
)
