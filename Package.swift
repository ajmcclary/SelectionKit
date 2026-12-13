// swift-tools-version: 6.3

import Foundation
import PackageDescription

/// A first-party dependency. Beside a checkout of the dependency (both packages
/// checked out as git submodules of one repository, in one directory) this is
/// that checkout, so a build that also names it by path sees one location for
/// the package. Anywhere else (a clone of this repository alone, or this
/// package resolved by URL) it is the published release. Set
/// `KIT_DEPENDENCIES=url` to get the release in either case.
func firstParty(_ directory: String, _ release: Package.Dependency) -> Package.Dependency {
    let here = Context.packageDirectory
    let files = FileManager.default
    guard ProcessInfo.processInfo.environment["KIT_DEPENDENCIES"] != "url",
          files.fileExists(atPath: "\(here)/../../.gitmodules"),
          files.fileExists(atPath: "\(here)/../\(directory)/Package.swift")
    else { return release }
    return .package(path: "../\(directory)")
}

let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .enableExperimentalFeature("StrictConcurrency"),
]

let package = Package(
    name: "SelectionKit",
    platforms: [
        .macOS(.v15),
        .iOS(.v18),
        .visionOS(.v2),
        .tvOS(.v18),
        .watchOS(.v11),
    ],
    products: [
        .library(name: "SelectionKit", targets: ["SelectionKit"]),
    ],
    dependencies: [
        firstParty(
            "FormattingKit",
            .package(url: "https://github.com/ajmcclary/FormattingKit.git", from: "1.0.0")
        ),
        .package(url: "https://github.com/pointfreeco/swift-composable-architecture", from: "1.26.2"),
        .package(url: "https://github.com/swiftlang/swift-docc-plugin", from: "1.5.0"),
    ],
    targets: [
        .target(
            name: "SelectionKit",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
                .product(name: "FormattingKit", package: "FormattingKit"),
            ],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "SelectionKitTests",
            dependencies: [
                "SelectionKit",
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
            ],
            swiftSettings: swiftSettings
        ),
    ]
)
