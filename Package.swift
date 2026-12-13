// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SymbolPalette",
    platforms: [
        .macOS(.v14)
    ],
    targets: [
        .executableTarget(
            name: "SymbolPalette",
            path: "Sources/SymbolPalette",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("Carbon"),
                .linkedFramework("ApplicationServices")
            ]
        )
    ]
)
