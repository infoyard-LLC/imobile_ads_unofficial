// swift-tools-version: 5.9
// The i-mobile SDK binary is NOT distributed with this package.
// Before building with Swift Package Manager, run:
//   scripts/setup_ios_sdk.sh /path/to/imobile_for_SP_app_iOS_SDK_x.x.x
// which places ImobileSdkAds.xcframework under Frameworks/ and adds the
// module maps required for `import ImobileSdkAds`.

import PackageDescription

let package = Package(
    name: "flutter_imobile_bridge",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "flutter-imobile-bridge", targets: ["flutter_imobile_bridge"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .binaryTarget(
            name: "ImobileSdkAds",
            path: "Frameworks/ImobileSdkAds.xcframework"
        ),
        .target(
            name: "flutter_imobile_bridge",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                "ImobileSdkAds"
            ],
            exclude: ["mobile_ad_network.h"],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ],
            linkerSettings: [
                .linkedFramework("AdSupport"),
                .linkedFramework("SystemConfiguration"),
                .linkedFramework("CoreLocation"),
                .linkedFramework("WebKit"),
                .linkedFramework("StoreKit")
            ]
        )
    ]
)
