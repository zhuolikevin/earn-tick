// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "EarnTick",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "EarnTick",
            path: "EarnTick",
            exclude: ["Assets.xcassets", "EarnTick.entitlements", "Info.plist"]
        ),
    ]
)
