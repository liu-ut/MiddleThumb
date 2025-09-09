// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "MiddleThumb",
    platforms: [.macOS(.v15)],
    targets: [
        .target(
            name: "MultitouchSupportObjC",
            path: "Sources/MultitouchSupportObjC",
            publicHeadersPath: ".",
            linkerSettings: [
                .unsafeFlags(["-F/System/Library/PrivateFrameworks/"]),
                .linkedFramework("MultitouchSupport"),
            ]
        ),
        .executableTarget(
            name: "middlethumb",
            dependencies: [
                "MultitouchSupportObjC",
            ],
            path: "Sources/MiddleThumb",
        ),
    ]
)
