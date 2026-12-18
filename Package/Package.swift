// swift-tools-version: 6.2
import PackageDescription

let package = Package(
  name: "CountingKit",
  platforms: [.iOS(.v16), .macOS(.v13)],
  products: [.library(name: "BlackjackCountingCore", targets: ["CountingCore"])],
  targets: [
    .target(name: "CountingCore", path: "Sources/BlackjackCounting"),
    .testTarget(name: "BlackjackCountingTests", dependencies: ["CountingCore"]),
  ]
)
