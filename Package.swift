// swift-tools-version:5.9
// Nur für die Tests der Zähl-Logik: im Ordner `swift test` ausführen.
// Die Watch-App selbst baust du über das Xcode-Projekt (siehe LIES-MICH.md).
import PackageDescription

let package = Package(
    name: "TennisScore",
    products: [
        .library(name: "ScoringCore", targets: ["ScoringCore"]),
    ],
    targets: [
        .target(name: "ScoringCore", path: "Sources/Shared"),
        .testTarget(name: "ScoringCoreTests", dependencies: ["ScoringCore"], path: "Tests/ScoringCoreTests"),
    ]
)
