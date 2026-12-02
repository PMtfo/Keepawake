// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "KeepAwake",
    platforms: [.macOS(.v11)],
    products: [.executable(name: "KeepAwake", targets: ["KeepAwake"])],
    targets: [.executableTarget(name: "KeepAwake", path: "Sources")]
)
