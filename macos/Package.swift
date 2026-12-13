// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "RetroGotchi",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "Retro-Gotchi", targets: ["RetroGotchi"])
    ],
    targets: [
        .executableTarget(
            name: "RetroGotchi",
            path: "Sources/RetroGotchi",
            swiftSettings: [
                .unsafeFlags(["-parse-as-library"])
            ]
        )
    ]
)
