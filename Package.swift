// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "ParallaxHeader",
    platforms: [
        .iOS(.v17),
        // macOS only so `swift test` runs on CI; the header is made for iPhone and iPad.
        .macOS(.v14),
    ],
    products: [
        .library(name: "ParallaxHeader", targets: ["ParallaxHeader"]),
    ],
    targets: [
        .target(name: "ParallaxHeader"),
        .testTarget(name: "ParallaxHeaderTests", dependencies: ["ParallaxHeader"]),
    ]
)
