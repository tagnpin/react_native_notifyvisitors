// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RNNotifyvisitors",
    platforms: [.iOS(.v13)],
    products: [
        .library(name: "RNNotifyvisitors", targets: ["RNNotifyvisitors"]),
    ],
    dependencies: [
        // React Native generates this package relative to the autolinked library.
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(url: "https://github.com/tagnpin/nvecta-ios-sdk.git", exact: "1.0.9"),
    ],
    targets: [
        .target(
            name: "RNNotifyvisitors",
            dependencies: [
                .product(name: "ReactHeaders", package: "ReactNative"),
                .product(name: "ReactNativeHeaders", package: "ReactNative"),
                .product(name: "notifyvisitors", package: "nvecta-ios-sdk"),
                .product(name: "notifyvisitorsNudges", package: "nvecta-ios-sdk"),
            ],
            path: "ios/RNNotifyvisitors",
            publicHeadersPath: "."
        ),
    ]
)
