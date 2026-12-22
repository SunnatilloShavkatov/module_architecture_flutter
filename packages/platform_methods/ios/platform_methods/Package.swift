// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "platform_methods",
    platforms: [
        .iOS("15.0"),
    ],
    products: [
        .library(name: "platform-methods", targets: ["platform_methods"]),
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
    ],
    targets: [
        // The generated Objective-C wrapper Dart calls PlatformMethodsApi through (see tool/ffigen.dart).
        .target(
            name: "platform_methods_c",
            path: "Sources/platform_methods_c",
            publicHeadersPath: "include",
            cSettings: [
                .headerSearchPath("."),
            ]
        ),
        .target(
            name: "platform_methods",
            dependencies: [
                "platform_methods_c",
                .product(name: "FlutterFramework", package: "FlutterFramework"),
            ],
            path: "Sources/platform_methods",
            resources: [
                .process("Resources/PrivacyInfo.xcprivacy"),
            ]
        ),
    ]
)
